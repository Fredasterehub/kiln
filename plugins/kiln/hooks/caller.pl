use Cwd qw(abs_path getcwd);
use POSIX qw(setpgid _exit);

sub cli {
    my ($family, $model, $effort, $mode, $schema, $base, $thread, $scratch) = @_;
    my @model = $model eq 'default' ? () : ('--model', $model);
    if ($family eq 'gpt') {
        my $login = qx(codex login status 2>&1);
        $? == 0 && $login =~ /\ALogged in using ChatGPT\s*\z/ or refuse('Codex must be signed in using ChatGPT.');
        my @run = ('codex', $scratch ? ('-C', $scratch) : (), 'exec', $thread ? ('resume') : ());
        my $brief = $scratch ? "Your writable check folder is $scratch. The product to read and run is " . getcwd() . '.' : '-';
        my @scratch_policy = $scratch ? qw(-c approval_policy=never -c sandbox_workspace_write.exclude_tmpdir_env_var=true
                                            -c sandbox_workspace_write.exclude_slash_tmp=true) : ();
        # On Windows Codex runs no command until its own sandbox is named, and the person's config stays unread.
        my @windows = $^O =~ /\A(?:MSWin32|msys|cygwin)\z/ ? ('-c', 'windows.sandbox="unelevated"') : ();
        return (@run, @model, qw(--ignore-user-config --ignore-rules --disable hooks --disable plugins --disable apps
                    -c model_provider=openai -c forced_login_method=chatgpt -c service_tier=default),
                '-c', "model_reasoning_effort=$effort", @windows, @scratch_policy, '--skip-git-repo-check', '--json', '-o', "$base.md",
                $schema ? ('--output-schema', "$base.schema.json") : (),
                $thread ? ('-c', "sandbox_mode=$mode", $thread, $brief) : ('-s', $mode, $brief));
    }
    my $path = "$ENV{HOME}/.gemini/antigravity-cli/settings.json";
    my $rules = plain($path) ? object($path)->{permissions} || {} : {};
    my @deny = ('mcp(*)', @{$rules->{deny} || []});
    my @allow;
    if ($scratch) {
        my $product = getcwd();
        push @deny, 'unsandboxed(*)', "write_file($product)", "write_file($product/**)";
        push @allow, "read_file($product)", "read_file($product/**)";
    } elsif ($mode eq 'read-only') {
        push @deny, 'write_file(*)', 'command(*)';
    }
    my $settings = JSON::PP->new->encode({ useG1Credits => JSON::PP::false, modelProvider => '',
                                          permissions => { allow => \@allow, deny => \@deny, ask => $rules->{ask} || [] } });
    return ('agy', @model, '--settings', $settings, qw(--sandbox --no-server --disable-slash-commands --output-format stream-json),
            $scratch ? ('--mode', 'auto') : $mode eq 'workspace-write' ? ('--mode', 'accept-edits') : (),
            $schema ? ('--json-schema', "$base.schema.json") : (), $thread ? ('--conversation', $thread) : ());
}

# Forward each event before looking at its result. An ordinary quiet turn can keep working.
sub invocation {
    my ($base, $scratch, @command) = @_;
    my $pid = open my $stream, '-|';
    defined $pid or refuse("Could not launch $command[0]: $!.");
    if (!$pid) {
        setpgid(0, 0);
        open STDERR, '>>', "$base.err" or _exit(126);
        open STDIN, '<', "$base.brief.md" or _exit(126);
        if ($scratch) {
            chdir $scratch or _exit(126);
            @ENV{qw(TMPDIR TMP TEMP)} = ($scratch) x 3;
        }
        exec @command or _exit(127);
    }
    open my $live, '>>:raw', "$base.jsonl" or refuse("Could not stream $base: $!.");
    { my $old = select $live; $| = 1; select $old }
    my ($first, $last, $thread, $error, $signal);
    my %signal_code = (HUP => 129, INT => 130, TERM => 143);
    local @SIG{qw(HUP INT TERM)} = map {
        my $name = $_; sub { $signal = $signal_code{$name}; kill($name, -$pid) || kill($name, $pid) }
    } qw(HUP INT TERM);
    while (my $line = <$stream>) {
        print {$live} $line;
        $last = eval { JSON::PP::decode_json($line) };
        next unless ref $last eq 'HASH';
        $first //= $last;
        $thread = $last->{thread_id} if ($last->{type} // '') eq 'thread.started';
        $error = $last->{message} // '' if ($last->{type} // '') eq 'error';
        if ($thread && ($error // '') =~ /^Reconnecting\.\.\. waiting for network\b/) {
            kill 'TERM', -$pid;
            close $stream;
            refuse("Resume the Codex call with thread $thread.\n$error");
        }
    }
    close $stream;
    my $code = $? >> 8 || ($? & 127 ? 128 + ($? & 127) : 0);
    $code = $signal if $signal;
    refuse("The call was stopped (exit $code).") if $code >= 128;
    return ($code, $first // {}, $last // {}, $error);
}
sub call_worker {
    my ($name, $family, $model, $effort, $mode, $jobname, $thread) = @_;
    $family eq 'claude' and refuse('Claude workers file answers from their session with the file command.');
    $family =~ /\A(?:gpt|antigravity)\z/ && $mode =~ /\A(?:read-only|workspace-write)\z/ or refuse('Name the worker family and access mode.');
    !$thread || $thread =~ /\A[0-9a-f-]{36}\z/ or refuse('Give the thread ID of the earlier call.');
    folder('.kiln/calls');
    my $base = getcwd() . '/.kiln/calls/' . safe_name($name);
    plain("$base.brief.md") or refuse("The brief is missing: $base.brief.md.");
    my $job = $jobname ne '-' ? object(job_file($jobname)) : undef;
    if ($job) {
        $job->{family} eq $family or refuse('The call does not belong to the job’s family.');
        job_version($job);
        ($job->{role} eq 'prover') == ($mode eq 'workspace-write') or refuse('Only the prover needs write access for this job.');
    }
    sysopen my $exit, "$base.exit", O_WRONLY | O_CREAT | O_EXCL or refuse("Call $name already exists or cannot be started.");
    my $failure = 1;
    eval {
        local %ENV = %ENV;
        delete @ENV{qw(OPENAI_API_KEY CODEX_API_KEY CODEX_ACCESS_TOKEN OPENAI_BASE_URL GEMINI_API_KEY GOOGLE_API_KEY
            GOOGLE_GENAI_USE_VERTEXAI ANTHROPIC_API_KEY ANTHROPIC_AUTH_TOKEN ANTHROPIC_BASE_URL CLAUDE_CODE_OAUTH_TOKEN
            CLAUDE_CODE_USE_BEDROCK CLAUDE_CODE_USE_VERTEX CLAUDE_CODE_USE_FOUNDRY CLAUDECODE)};
        $ENV{CLAUDE_CODE_DISABLE_FAST_MODE} = '1';
        my $binary = $family eq 'gpt' ? 'codex' : 'agy';
        qx(command -v $binary 2>/dev/null);
        $? == 0 or refuse("$binary is not installed.");
        my ($temp, $scratch);
        if ($job && $job->{role} eq 'checker') {
            $temp = File::Temp->newdir('kiln-check-XXXXXXXX', TMPDIR => 1);
            $scratch = abs_path("$temp");
            defined $scratch && index("$scratch/", getcwd() . '/') != 0
                or refuse('The checker needs a temporary folder outside the product.');
            $mode = 'workspace-write' if $family eq 'gpt';
        }
        store("$base.schema.json", schema($job->{role})) if $job;
        for my $seat ($model, $model eq 'default' ? () : 'default') {
            my ($code, $first, $last, $error) =
                invocation($base, $scratch, cli($family, $seat, $effort, $mode, $job, $base, $thread, $scratch));
            my $result = $family eq 'antigravity' ? $last->{result} || {} : {};
            my $done = $family eq 'gpt' ? ($last->{type} // '') eq 'turn.completed'
                : ($result->{status} // '') eq 'SUCCESS' && ($first->{init}{model} // '') =~ /^gemini-/;
            if ($code || !$done) {
                my $last_error = $last->{error};
                my $detail = ref $last_error eq 'HASH' ? $last_error->{message} : $last_error;
                $detail //= $result->{error} // $error // '';
                my $diagnostic = plain("$base.err") ? Encode::decode_utf8(bytes("$base.err")) : '';
                $failure = $code || 1;
                if ($seat ne 'default' && grep { present($_) && /invalid model|model.*not supported|model.*not found/i }
                    ($detail, $diagnostic)) {
                    print "Model unavailable. Retrying once with the tool's default.\n";
                    next;
                }
                my $summary = $family eq 'gpt' ? 'The Codex call failed.' : 'Check the network and the Antigravity sign-in.';
                my $words = present($detail) ? $detail : $diagnostic;
                $words =~ s/\s+\z//;
                refuse(present($words) ? "$summary\n$words" : $summary);
            }
            my $raw = $family eq 'gpt' ? bytes("$base.md") : $result->{response} // $result->{result};
            if ($job) {
                my $answer = $family eq 'gpt' ? decode_object($raw, 'The Codex answer') : $result->{structured_output};
                lock_run();
                file_answer($job, $answer);
            } else {
                present($raw) or refuse('The worker left no answer.');
                save("$base.md", $family eq 'gpt' ? $raw : Encode::encode_utf8($raw));
                print "Answer in $base.md.\n";
            }
            last;
        }
        1;
    } or do {
        my $error = $@ || "The call failed.\n";
        save("$base.reason", Encode::encode_utf8($error));
        $failure = $1 if $error =~ /stopped \(exit (\d+)\)/;
        print {$exit} "$failure\n";
        print STDERR $error;
        exit $failure;
    };
    print {$exit} "0\n";
    close $exit or refuse("Could not finish $base.exit: $!.");
}
1;
