# The release contains tracked paths and the extra source files named by Kiln.
use Cwd ();
use Encode qw(decode encode FB_CROAK LEAVE_SRC);
use File::Find ();

sub excluded {
    my ($path, $own) = @_;
    return $path =~ m{(?:^|/)(?:\.git|\.kiln(?:-old(?:-\d+)?)?|\.DS_Store|\.env(?:\.[^/]+)?|\.netrc|\.npmrc|\.pypirc)(?:/|$)}
        || $path =~ m{(?:^|/)\.claude/settings\.local\.json$}
        || grep { $path eq $_ || index($path, "$_/") == 0 } @$own;
}
sub local_path {
    my ($path) = @_;
    my $windows = $^O =~ /\A(?:MSWin32|msys|cygwin)\z/;
    length($path) && $path !~ m{(?:^/|\0|(?:^|/)\.\.?(/|$))}
        && !($windows && $path =~ m{(?:^[A-Za-z]:|\\)}) or refuse("Name a local file: $path.");
    my $parent = $path;
    while ($parent =~ s{/[^/]+$}{}) {
        !-l $parent && (!-d _ || -x _) or refuse("Could not read product directory $parent.");
    }
    return $path;
}
sub hash_file {
    my ($path) = @_;
    plain($path) or refuse("Missing or unreadable: $path.");
    open my $file, '<:raw', $path or refuse("Could not read $path: $!.");
    return Digest::SHA->new(256)->addfile($file)->hexdigest;
}
# Git itself says whether this is a checkout. Any other failure of Git is told, never read as an empty list.
sub in_git_worktree {
    my $said = do { local $ENV{LC_ALL} = 'C'; qx(git rev-parse --is-inside-work-tree 2>&1) };
    return $said =~ /^true$/m if $? == 0;
    return 0 if $? != -1 && $? >> 8 == 128 && $said =~ /not a git repository/;
    return 0 if ($? == -1 || $? >> 8 == 127) && !-e '.git';
    refuse('This checkout needs Git to list tracked files. ' . ($said // ''));
}
sub git_files {
    my ($dir, $kind, @flags) = @_;
    open my $git, '-|', 'git', '-C', $dir, 'ls-files', @flags, '-z'
        or refuse("This checkout needs Git to list $kind. Could not start Git: $!.");
    binmode $git, ':raw';
    my $files = do { local $/; <$git> // '' };
    my $where = $dir eq '.' ? '' : " in $dir";
    close $git or refuse("Git could not list $kind$where.");
    return split /\0/, $files;
}
sub index_gitlinks {
    my ($tracked, $dir) = @_;
    for my $entry (git_files($dir, 'index entries', '--cached', '--stage')) {
        my ($oid, $name) = $entry =~ /\A160000 ([0-9a-f]+) \d\t(.*)\z/s;
        next unless defined $name;
        my $path = $dir eq '.' ? $name : "$dir/$name";
        if (exists $tracked->{$path}) {
            $tracked->{$path} = $oid;
        } elsif (!-l $path && -e "$path/.git") {
            local @ENV{qw(GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_COMMON_DIR)};
            delete @ENV{qw(GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_COMMON_DIR)};
            index_gitlinks($tracked, local_path($path));
        }
    }
}
sub product_paths {
    my ($extra) = @_;
    # The JSON declaration has always stored one character per filename byte.
    $extra //= plain('.kiln/product.json')
        ? [map { encode('ISO-8859-1', $_, FB_CROAK | LEAVE_SRC) } @{object('.kiln/product.json')->{extra}}] : [];
    my $status = plain('.kiln/status.md') ? bytes('.kiln/status.md') : '';
    my ($own) = $status =~ /^The person's own files:\s*([^\n]*)/m;
    my @own = map { s/^\s*`?(?:\.\/)?|[\s`\/]+$//gr } split /,/, $own // '';
    my $in_git = in_git_worktree();
    my %tracked;
    if ($in_git) {
        %tracked = map { $_ => '' } git_files('.', 'tracked files', '--cached', '--recurse-submodules');
        index_gitlinks(\%tracked, '.');
    }
    my %paths = map { $_ => $tracked{$_} } grep { !excluded($_, \@own) } keys %tracked;
    # Explicitly released product files take precedence over the task's protected-file list.
    for (grep { !excluded($_, []) } @$extra) { $paths{$_} = $tracked{$_} // '' }
    return (\%paths, \@own, [grep { !exists $paths{$_} } keys %tracked], $in_git);
}
sub listing {
    my ($paths) = product_paths(@_);
    my @rows;
    for my $path (sort keys %$paths) {
        local_path($path);
        my $entry = $paths->{$path} ? 'submodule ' . $paths->{$path}
            : -l $path ? 'link ' . sha256_hex(readlink($path) // '')
            : !-e $path ? 'missing' : (-x _ ? 'executable ' : 'file ') . hash_file($path);
        push @rows, "$entry " . path_label($path);
    }
    return join("", map { "$_\n" } @rows);
}
sub release_version {
    my ($listed) = @_;
    $listed =~ /^(?:file|link|executable|submodule) /m
        or refuse('There are no product files in the release. Add them to Git or name them with release.');
    return sha256_hex($listed);
}
sub version { release_version(listing()) }
sub job_version {
    my ($job) = @_;
    my $subject = ($job->{scope} // '') eq 'plan' ? 'plan' : 'product';
    my $current = $subject eq 'plan' ? hash_file('.kiln/plan.md') : version();
    !defined $job->{version} || $current eq $job->{version}
        or refuse("The $subject changed after job $job->{name} opened.");
    return $current;
}
sub path_note {
    my ($label, @paths) = @_;
    return unless @paths;
    my (%folders, @names);
    for my $path (@paths) {
        if ($path =~ m{\A([^/]+)/.}) { push @{$folders{$1}}, $path }
        else { push @names, $path }
    }
    my @groups;
    for my $folder (sort keys %folders) {
        my $members = $folders{$folder};
        if (@$members == 1) { push @names, $members->[0] }
        else { push @groups, quoted_path("$folder/") . ' (' . scalar(@$members) . ' files)' }
    }
    return "$label: " . join(', ', sort @groups, map { quoted_path($_) } @names) . '.';
}
sub path_label {
    my ($path) = @_;
    my $name = eval { decode('UTF-8', $path, FB_CROAK | LEAVE_SRC) };
    return defined $name ? JSON::PP::encode_json($name)
        : 'bytes ' . JSON::PP::encode_json(decode('ISO-8859-1', $path));
}
sub quoted_path { decode_utf8(path_label($_[0])) }
sub release_notes {
    my ($paths, $own, $excluded_tracked, $in_git) = product_paths(@_);
    my @candidates;
    if ($in_git) {
        @candidates = git_files('.', 'unlisted files', '--others', '--exclude-standard');
    } else {
        File::Find::find({ no_chdir => 1, wanted => sub {
            my $path = $File::Find::name =~ s{^\./}{}r;
            return if $path eq '.';
            if (excluded($path, $own)) {
                $File::Find::prune = 1;
                return;
            }
            push @candidates, $path if -l $File::Find::name || -f _;
        } }, '.');
    }
    my @other = grep { !exists $paths->{$_} && !excluded($_, $own) } @candidates;
    return (path_note('Unlisted files outside the release', @other),
            path_note('Tracked files outside the release', @$excluded_tracked));
}
sub release {
    my %extra = map { local_path(s{^\./}{}r) => 1 } @_;
    for (sort keys %extra) {
        !excluded($_, []) && (-f $_ || -l $_) or refuse("Cannot include $_ as a product file.");
    }
    my @extra = sort keys %extra;
    my $version = release_version(listing(\@extra));
    my @notes = release_notes(\@extra);
    store('.kiln/product.json', { extra => [map { decode('ISO-8859-1', $_) } @extra] });
    print "$version\n";
    print "$_\n" for @notes;
}
sub agreement {
    my $vision = decode_utf8(bytes('.kiln/vision.md'));
    my ($body) = $vision =~ /^## Promises\s*\n(.*?)(?=^## |\z)/ms;
    my ($mode) = $vision =~ /^Show: *(screen|command) *\r?$/m;
    my ($builder) = bytes('.kiln/crew.md') =~ /^Crew: *(claude|gpt|antigravity)\b/m;
    $builder or refuse('The voice has not recorded who built the product.');
    defined $body && $mode or refuse('The agreed page needs promises and a way to show them.');
    for my $line (split /\n/, $body) {
        next unless $line =~ /^[ \t*-]*P\d/;
        $line =~ /^[ \t]*[-*] \*\*P\d+\.[ \t]+\S/
            or refuse("Write this promise as - **P1. The promise.**\n$line");
    }
    my (%words, %deferred);
    while ($body =~ /^[ \t]*[-*] \*\*(P\d+)\.\s+(.*?)(?=^[ \t]*[-*] \*\*P\d+\.|\z)/msg) {
        my ($id, $wording) = ($1, $2);
        exists $words{$id} and refuse("The agreed page repeats $id.");
        if ($wording =~ /\bput[ \t]+off\s*:/i) {
            $wording =~ s/\s+Put off:\s*(\S.*?)\s*\z//s
                or refuse("Write the deferral for $id as plain Put off: followed by the reason at the end of the promise.");
            my $reason = $1;
            $wording !~ /[-\x{2013}\x{2014}(\[]\s*\z/ && $wording !~ /\bput[ \t]+off\s*:/i
                or refuse("Write the deferral for $id as plain Put off: followed by the reason at the end of the promise.");
            $deferred{$id} = $reason;
        }
        $wording =~ s/\s+/ /g;
        $wording =~ s/^ | $//g;
        $words{$id} = $wording;
    }
    keys %words or refuse('The agreed page needs promises.');
    my $plan = plain('.kiln/plan.md');
    my %scopes = $plan ? map { $_ => 1 } bytes('.kiln/plan.md') =~ /^### (M\d+)\b/mg : (product => 1);
    return { words => \%words, deferred => \%deferred, screen => $mode eq 'screen', builder => $builder,
             scopes => \%scopes, plan => $plan };
}
sub active { my ($page) = @_; sort grep { !exists $page->{deferred}{$_} } keys %{$page->{words}} }
sub check_words {
    my ($facts, $page) = @_;
    for (keys %{$facts->{promises}}) {
        !exists $page->{words}{$_} || $facts->{promises}{$_} eq $page->{words}{$_}
            or refuse("The words of $_ changed. Give the changed promise a new ID.");
    }
}
sub capture {
    my ($name) = @_;
    my $file = ".kiln/proof/$name";
    plain($file) && -s _ or refuse("proof/$name is missing or empty.");
    open my $in, '<:raw', $file or refuse("Could not read proof/$name: $!.");
    read $in, my $header, 8;
    $name =~ /\.png$/ && $header ne "\x89PNG\r\n\x1a\n" and refuse("proof/$name is not a PNG.");
    $name eq 'film.mp4' && substr($header, 4) ne 'ftyp' and refuse('proof/film.mp4 is not an MP4.');
    $name =~ /\.txt$/ && !present(bytes($file)) and refuse("proof/$name has no captured output.");
    return hash_file($file);
}
1;
