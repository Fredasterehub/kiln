use strict;
use warnings;
use FindBin;
use Fcntl qw(:flock :DEFAULT);
use File::Temp qw(tempfile);
use JSON::PP;
use Digest::SHA qw(sha256_hex);
use Encode qw(decode_utf8);

my $json = JSON::PP->new->utf8->canonical->allow_nonref;
my $root = '.kiln';
my $proof = "$root/proof";
my $ledger = "$root/facts.json";
sub refuse { die "$_[0]\n" }
sub plain { !-l $_[0] && -f _ }
sub bytes {
    plain($_[0]) or refuse("Missing or unreadable: $_[0].");
    open my $file, '<:raw', $_[0] or refuse("Could not read $_[0]: $!.");
    return do { local $/; <$file> // '' };
}
sub decode_object {
    my ($raw, $where) = @_;
    my $value = eval { $json->decode($raw) };
    ref $value eq 'HASH' or refuse("$where must contain one JSON object.");
    return $value;
}
sub object { decode_object(bytes($_[0]), $_[0]) }
sub save {
    my ($path, $raw) = @_;
    my ($file, $temp) = tempfile('.kiln-XXXXXXXX', DIR => ($path =~ m{^(.+)/} ? $1 : '.'));
    binmode $file, ':raw';
    (print {$file} $raw) && close($file) && rename($temp, $path) or do {
        unlink $temp;
        refuse("Could not save $path: $!.");
    };
}
sub store { save($_[0], $json->encode($_[1]) . "\n") }
sub present { defined $_[0] && !ref $_[0] && $_[0] =~ /\S/ }
sub safe_name { $_[0] =~ /\A[A-Za-z0-9][A-Za-z0-9_-]*\z/ or refuse("Invalid name: $_[0]."); $_[0] }
sub job_file { "$root/jobs/" . safe_name($_[0]) . '.json' }
sub folder {
    !-l $_[0] && (-d _ || mkdir $_[0]) or refuse("Kiln needs a local directory at $_[0].");
}
sub history { plain($ledger) ? object($ledger) : { answers => [], promises => {} } }
sub last_role {
    my ($facts, $role) = @_;
    return (grep { $_->{role} eq $role } reverse @{$facts->{answers}})[0];
}
require "$FindBin::Bin/product.pl";
require "$FindBin::Bin/answer.pl";
require "$FindBin::Bin/caller.pl";

sub arrange {
    my ($name, $role, $family, $scope, @assigned) = @_;
    my $path = job_file($name);
    !-e $path && !-l $path or refuse("Job $name already exists.");
    $family =~ /\A(?:claude|gpt|antigravity)\z/ or refuse("Unknown family: $family.");
    my $page = agreement();
    my $facts = history();
    check_words($facts, $page);
    my $job = { name => $name, role => $role, family => $family, promises => [active($page)] };
    # A check of some promises says nothing about the others.
    my %active = map { $_ => 1 } @{$job->{promises}};
    my @findings = grep { !$active{$_} } @assigned;
    $job->{promises} = [grep { $active{$_} } @assigned] if @findings < @assigned;
    $job->{scope} = $scope if $role eq 'checker';
    $job->{version} = job_version($job);
    if ($role eq 'checker') {
        ($scope eq 'plan' ? $page->{plan} : $page->{scopes}{$scope}) or refuse("The plan does not name $scope.");
        my %seen;
        my $open = open_findings($facts);
        for (@findings) {
            exists $open->{$_} && !$seen{$_}++ or refuse("There is no unassigned open finding named $_ in this job.");
        }
        $job->{findings} = \@findings;
    } elsif ($role eq 'prover') {
        if (-d $proof) {
            folder("$root/past");
            my $number = 1;
            $number++ while -e "$root/past/proof-$number" || -l "$root/past/proof-$number";
            rename $proof, "$root/past/proof-$number" or refuse("Could not archive the last proof: $!.");
        }
        folder($proof);
        save("$proof/job", $name);
    } elsif ($role eq 'witness') {
        my $report = current_report($facts, $job->{version});
        $job->{report} = $report->{name};
        $family ne $report->{family} or refuse("Another family must watch this film.");
        exists $report->{capture}{'film.mp4'} or refuse('The report has no sealed film.');
    } else { refuse("Unknown role: $role.") }
    store($path, $job);
    print "$name $job->{version}\n";
}
sub current_report {
    my ($facts, $now) = @_;
    my $report = last_role($facts, 'prover') or refuse('The prover left no accepted report.');
    $report->{version} eq $now or refuse('The prover used a different product version.');
    plain("$proof/job") && bytes("$proof/job") eq $report->{name} or refuse('The proof belongs to a different job.');
    for my $name (sort keys %{$report->{capture}}) {
        capture($name) eq $report->{capture}{$name} or refuse("proof/$name changed after capture.");
    }
    return $report;
}
sub finish {
    my $page = agreement();
    my $facts = history();
    check_words($facts, $page);
    my @active = active($page);
    my @deferred = map { "$_: put off. $page->{deferred}{$_}" } sort keys %{$page->{deferred}};
    @active or refuse(join "\n", 'No promise was left to show.', @deferred);
    my $now = version();
    my $report = current_report($facts, $now);
    my %proved = map { $_->{promise} => $_ } @{$report->{answer}{outcomes}};
    for my $id (@active) {
        $proved{$id} or refuse("The prover did not answer $id.");
        $proved{$id}{result} eq 'shown' or refuse("$id $proved{$id}{result}. $proved{$id}{observation}");
        my $name = promise_capture($page, $id);
        exists $report->{capture}{$name} or refuse("Seal $name in a new proof for $id.");
    }
    my @reviews = grep { $_->{role} eq 'checker' } @{$facts->{answers}};
    my @checks = grep { $_->{scope} eq 'plan' || exists $_->{answer}{untried} } @reviews;
    grep { $_->{scope} ne 'plan' } @checks or refuse('The checker left no accepted review of the product.');
    my %checked = map { $_->{scope} => 1 } @checks;
    for ('plan', sort grep { $_ ne 'product' } keys %{$page->{scopes}}) {
        next if $_ eq 'plan' && !$page->{plan};
        $checked{$_} or refuse("No checker reviewed $_.");
    }
    (grep { $_->{scope} ne 'plan' } reverse @checks)[0]->{version} eq $now or refuse('The checker read a different product version.');
    check_attempts($page, \@checks, \@active);
    my $open = open_findings($facts);
    for (sort keys %$open) { refuse("The finding $_ still needs an answer.") }
    my @notes;
    my $witness = last_role($facts, 'witness');
    my %moments;
    for my $look (@{$facts->{answers}}) {
        next unless $look->{role} eq 'witness' && $look->{version} eq $now;
        $moments{$_->{promise}} = $_->{moment} for @{$look->{answer}{outcomes}};
    }
    for my $id (@active) {
        ($moments{$id} // '') ne 'unseen' or refuse("The witness did not see $id.");
    }
    if ($page->{screen}) {
        exists $report->{capture}{'film.mp4'} or refuse('The journey was not filmed.');
        if ($witness && $witness->{report} eq $report->{name}) {
            my %seen = map { $_->{promise} => $_->{moment} } @{$witness->{answer}{outcomes}};
            for my $id (@active) {
                present($seen{$id}) && $seen{$id} ne 'unseen' or refuse("The witness did not see $id.");
            }
            push @notes, "Watched by $witness->{family}.";
        } elsif (last_role($facts, 'no-witness') && last_role($facts, 'no-witness')->{report} eq $report->{name}) {
            push @notes, 'No witness. ' . last_role($facts, 'no-witness')->{reason};
        } else { refuse('No other family watched the film.') }
    }
    my $builder = $page->{builder};
    push @notes, "Checked by $checks[-1]{family}.";
    push @notes, "A review came from the builder's own family ($builder)."
        if grep { $_->{family} eq $builder } @checks;
    push @notes, @deferred;
    my %findings = map { %{$_->{findings}} } @reviews;
    for my $check (@reviews) {
        for my $decision (@{$check->{answer}{tried}}) {
            next unless $decision->{result} eq 'set_aside';
            my $id = $decision->{finding};
            push @notes, "Finding $id set aside. $findings{$id}{observation} Reason: $decision->{reason}";
        }
    }
    push @notes, earlier_outcomes($facts, $page, $report, $witness);
    push @notes, release_notes();
    print join("\n", 'demonstrated', @notes), "\n";
}

sub check_attempts {
    my ($page, $checks, $active) = @_;
    my (%covered, %missed, %tried);
    my %carried;
    for my $check (@$checks) {
        my $scope = $check->{scope};
        # The first full look carries along what only a plan look found. Once that broke on the product, it is a repair like any other.
        my $replay = grep { !$carried{$_->{finding}} } @{$check->{answer}{tried}};
        if ($scope eq 'plan') { $carried{$_} = 1 for keys %{$check->{findings}} }
        else { delete $carried{$_->{finding}} for grep { broke($_) } @{$check->{answer}{tried}} }
        next unless $page->{scopes}{$scope};
        # A replay checks the repair on this version. Its assignment is narrower than a full look.
        next if $replay;
        my %opened = map { $_ => 1 } @{$check->{promises} // []};
        my %omitted = map { $_->{promise} => $_->{reason} } @{$check->{answer}{untried}};
        my $version = $check->{version};
        for my $id (@$active) {
            # Old jobs keep explicit omissions, but cannot establish which promises they tried.
            next unless $opened{$id} || !exists $check->{promises};
            if (exists $omitted{$id}) {
                $missed{$scope}{$id} = $omitted{$id} unless $tried{$scope}{$id}{$version};
            } elsif ($opened{$id}) {
                $covered{$id} = 1;
                # Filing checks the version. In ledger order a try answers earlier omissions.
                $tried{$scope}{$id}{$version} = 1;
                delete $missed{$scope}{$id};
            }
        }
    }
    for my $scope (sort keys %missed) {
        for my $id (sort keys %{$missed{$scope}}) {
            refuse("A checker still needs to try $id in $scope on this version. $missed{$scope}{$id}");
        }
    }
    for my $id (@$active) {
        $covered{$id} or refuse("No checker tried $id. Open a new product or milestone check and have the checker try $id.");
    }
}

my ($op, @args) = @ARGV;
binmode STDOUT, ':utf8';
binmode STDERR, ':utf8';
chdir($ENV{CLAUDE_PROJECT_DIR} // '.') or refuse("Could not open the project: $!.");
my $lock;
sub lock_run {
    !-l "$root/lock" or refuse('The run lock must be local.');
    open $lock, '>>', "$root/lock" or refuse("Could not open the run lock: $!.");
    flock $lock, LOCK_EX or refuse("Could not lock the run: $!.");
}

eval {
    !-l $root && -d _ or refuse('There is no local Kiln run.');
    !-l $proof && !-l "$root/jobs" && !-l $ledger or refuse('The evidence must stay in the local run.');
    if (!defined $op) { finish() }
    elsif ($op eq 'version') { print version(), "\n" }
    elsif ($op eq 'list') { print decode_utf8(listing()) }
    elsif ($op eq 'call') { call_worker(@args) }
    else {
        lock_run();
        if ($op eq 'release') { release(@args) }
        elsif ($op eq 'open') { folder("$root/jobs"); arrange(@args) }
        elsif ($op eq 'file') {
            my ($name, $source) = @args;
            my $job = object(job_file($name));
            $job->{family} eq 'claude' or refuse('The caller files this outside job itself.');
            file_answer($job, object($source));
        } elsif ($op eq 'no-witness') {
            present($args[0]) or refuse('Say why there is no witness.');
            my $facts = history();
            my $report = current_report($facts, version());
            push @{$facts->{answers}}, { role => 'no-witness', report => $report->{name}, reason => decode_utf8($args[0]) };
            store($ledger, $facts);
        } else { refuse("Unknown gate command: $op.") }
    }
    1;
} or do {
    my $error = $@ || "Kiln could not read the evidence.\n";
    if (defined $op) { print STDERR $error; exit 1 }
    print "built, not demonstrated\n$error";
};
