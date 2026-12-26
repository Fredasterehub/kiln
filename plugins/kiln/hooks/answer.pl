# One form describes both the CLI's output and the local filing check.
sub text_field { { type => 'string', @_ ? (enum => [@_]) : () } }
sub items { { type => 'array', items => $_[0] } }
sub fields {
    my %properties = @_;
    return { type => 'object', properties => \%properties, required => [sort keys %properties],
             additionalProperties => JSON::PP::false };
}
sub schema {
    my ($role) = @_;
    my $text = text_field();
    return fields(
        ran => $text,
        found => items(fields(kind => text_field(qw(promise harm)), target => $text, cases => items($text), observation => $text)),
        tried => items(fields(finding => $text, result => text_field(qw(retried set_aside)),
                              cases => items(text_field(qw(held broke not_tried))), reason => $text)),
        untried => items(fields(promise => $text, reason => $text))
    ) if $role eq 'checker';
    return fields(directions => $text, outcomes => items(fields(
        promise => $text, result => text_field(qw(shown failed not_shown)), observation => $text
    ))) if $role eq 'prover';
    return fields(outcomes => items(fields(promise => $text, moment => $text, observation => $text)));
}
sub form {
    my ($schema, $value, $name) = @_;
    if ($schema->{type} eq 'object') {
        ref $value eq 'HASH' or refuse("$name needs an object.");
        for (sort keys %$value) { exists $schema->{properties}{$_} or refuse("$name has an unknown field: $_.") }
        for (@{$schema->{required}}) {
            exists $value->{$_} or refuse("$name is missing $_.");
            form($schema->{properties}{$_}, $value->{$_}, "$name.$_");
        }
    } elsif ($schema->{type} eq 'array') {
        ref $value eq 'ARRAY' or refuse("$name needs a list.");
        form($schema->{items}, $value->[$_], "$name entry " . ($_ + 1)) for 0 .. $#$value;
    } else {
        present($value) && JSON::PP::encode_json($value) =~ /^"/ or refuse("$name needs text.");
        !$schema->{enum} || grep { $_ eq $value } @{$schema->{enum}} or refuse("$name has an unknown outcome: $value.");
    }
}
sub open_findings {
    my ($facts) = @_;
    my %open;
    for (@{$facts->{answers}}) {
        next unless $_->{role} eq 'checker';
        my $look = $_;
        for my $retry (@{$look->{answer}{tried}}) {
            my $id = $retry->{finding};
            my $finding = $open{$id} or next;
            if (broke($retry)) {
                # It broke here. From now on it belongs to this version, wherever it was found first.
                $open{$id} = { %$finding, scope => $look->{scope}, version => $look->{version} };
            } elsif ($retry->{result} eq 'set_aside' || held($retry) && $look->{version} ne $finding->{version}) {
                delete $open{$id};
            }
        }
        @open{keys %{$look->{findings}}} = values %{$look->{findings}};
    }
    return \%open;
}
sub broke { scalar grep { $_ eq 'broke' } @{$_[0]{cases}} }
sub held { @{$_[0]{cases}} && !grep { $_ ne 'held' } @{$_[0]{cases}} }
sub review {
    my ($job, $answer, $page, $facts) = @_;
    my $open = open_findings($facts);
    my %assigned = map { $_ => 1 } @{$job->{findings}};
    my %untried;
    for my $item (@{$answer->{untried}}) {
        my $id = $item->{promise};
        exists $page->{words}{$id} or refuse("The agreed page does not list $id.");
        !$untried{$id}++ or refuse("Give one reason why $id was not tried.");
    }
    my %new;
    for my $retry (@{$answer->{tried}}) {
        my $id = $retry->{finding};
        my $finding = $open->{$id} or refuse("There is no open finding named $id.");
        delete $assigned{$id} or refuse("Finding $id was not assigned or was answered twice.");
        if ($retry->{result} eq 'set_aside') {
            @{$retry->{cases}} == 0 or refuse("Give $id a reason without claiming a replay when setting it aside.");
        } else {
            @{$retry->{cases}} == @{$finding->{cases}} or refuse("Give a result for every case of $id.");
            !held($retry) || $job->{version} ne $finding->{version}
                or refuse("The product stayed the same for $id. If the original finding was wrong, set it aside with the reason.");
        }
    }
    for (sort keys %assigned) { refuse("There is no answer for finding $_.") }
    for my $found (@{$answer->{found}}) {
        $found->{kind} ne 'promise' || exists $page->{words}{$found->{target}}
            or refuse("The agreed page does not list $found->{target}.");
        @{$found->{cases}} or refuse('A finding needs at least one case to retry.');
        my $id = "$job->{name}-" . (1 + keys %new);
        $new{$id} = { %$found, scope => $job->{scope}, version => $job->{version} };
    }
    return (findings => \%new);
}
sub promise_capture {
    my ($page, $id) = @_;
    return $id . ($page->{screen} ? '.png' : '.txt');
}
sub outcomes {
    my ($job, $answer, $page, $facts) = @_;
    my (%seen, %capture);
    for my $result (@{$answer->{outcomes}}) {
        my $id = $result->{promise};
        exists $page->{words}{$id} or refuse("The agreed page does not list $id.");
        !$seen{$id}++ or refuse("Give one outcome for $id.");
        if ($job->{role} eq 'witness') {
            $result->{moment} =~ /\A(?:\d+:[0-5]\d|unseen)\z/ or refuse("Give a moment or unseen for $id.");
        } elsif ($result->{result} eq 'shown') {
            my $name = promise_capture($page, $id);
            $capture{$name} = capture($name);
        }
    }
    for (active($page)) { $seen{$_} or refuse("No outcome for $_.") }
    if ($job->{role} eq 'witness') {
        current_report($facts, $job->{version})->{name} eq $job->{report} or refuse('The witness needs the new film.');
        return ();
    }
    bytes('.kiln/proof/job') eq $job->{name} or refuse('The proof belongs to a different job.');
    if ($page->{screen} && (plain('.kiln/proof/film.mp4') || !grep { $_->{result} ne 'shown' } @{$answer->{outcomes}})) {
        $capture{'film.mp4'} = capture('film.mp4');
    }
    return (capture => \%capture);
}
sub earlier_outcomes {
    my ($facts, $page, $report, $witness) = @_;
    my %current = (prover => $report);
    $current{witness} = $witness if $witness && $witness->{report} eq $report->{name};
    my @notes;
    for my $answer (@{$facts->{answers}}) {
        my $role = $answer->{role};
        next unless $role eq 'prover' || $role eq 'witness';
        for my $outcome (@{$answer->{answer}{outcomes}}) {
            my $id = $outcome->{promise};
            next unless ($outcome->{result} // '') eq 'failed' || ($outcome->{moment} // '') eq 'unseen';
            my $old = $outcome->{result} // $outcome->{moment};
            if (!exists $page->{words}{$id}) {
                push @notes, "$id is off the page. An earlier outcome was $old. $outcome->{observation}";
                next;
            }
            my $latest = $current{$role};
            next unless $latest && $answer->{name} ne $latest->{name} && $answer->{version} eq $latest->{version};
            my ($new) = grep { $_->{promise} eq $id } @{$latest->{answer}{outcomes}};
            next unless $new && (($new->{result} // '') eq 'shown' || (($new->{moment} // 'unseen') ne 'unseen'));
            my $now = $new->{result} // "seen at $new->{moment}";
            push @notes, "$id was $old. $outcome->{observation} A later $role reported it $now. $new->{observation}";
        }
    }
    return @notes;
}
sub file_answer {
    my ($job, $answer) = @_;
    form(schema($job->{role}), $answer, 'Answer');
    my $facts = history();
    !grep { ($_->{name} // '') eq $job->{name} } @{$facts->{answers}} or refuse("Job $job->{name} has already filed.");
    job_version($job);
    my $page = agreement();
    check_words($facts, $page);
    my %detail = $job->{role} eq 'checker' ? review($job, $answer, $page, $facts) : outcomes($job, $answer, $page, $facts);
    push @{$facts->{answers}}, { %$job, %detail, answer => $answer };
    @{$facts->{promises}}{keys %{$page->{words}}} = values %{$page->{words}};
    store('.kiln/facts.json', $facts);
    my $open = open_findings($facts);
    print "Filed $job->{name}.", (keys %$open ? ' Open findings: ' . join(', ', sort keys %$open) . '.' : ''), "\n";
    print "Ran: $answer->{ran}\n" if $job->{role} eq 'checker';
    print "Not tried $_->{promise}. $_->{reason}\n" for @{$answer->{untried} || []};
}
1;
