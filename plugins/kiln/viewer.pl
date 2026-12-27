# Open a worker's log in Herdr, or follow that worker in an ordinary terminal.
use strict;
use warnings;
use utf8;
use Cwd 'abs_path';
use Digest::SHA 'sha256_hex';
use Encode qw(decode_utf8 encode_utf8);
use JSON::PP 'decode_json';

binmode STDOUT, ':utf8';
$| = 1;

sub json { return eval { decode_json($_[0]) } }

sub text_file {
  open my $in, '<:raw', $_[0] or return '';
  local $/;
  return <$in> // '';
}

sub printable {
  my $text = shift // '';
  $text =~ s/\e\][^\a\e]*(?:\a|\e\\)//g;  # terminal titles and similar sequences
  $text =~ s/\e\[[0-?]*[ -\/]*[@-~]//g;
  $text =~ s/[^\P{Cc}\n\t]//g;
  $text =~ s/^\s+|\s+$//g;
  return $text;
}

sub state { print "\e]7501;state=$_[0]\e\\" }

# An empty line before each statement keeps them apart, however narrow the pane.
sub show {
  my $text = printable $_[0];
  print "\n$text\n" if length $text;
}

sub say_words {
  my ($turn, $text) = @_;
  return unless defined $text && !ref $text;
  $text = printable $text;
  my $content = $text =~ s/\A```(?:json)?\s*([\[{].*)\s*```\z/$1/isr;
  return if !length($text) || ref json(encode_utf8 $content) || $text eq ($turn->{words} // '');
  $turn->{words} = $text;
  show($text);
}

sub event {
  my ($turn, $row) = @_;
  my $type = $row->{type} // '';
  my $item = $row->{item};
  if ($type eq 'user' && ref $row->{message} eq 'HASH') {
    # A new message, not a tool's result, takes a Claude worker up again.
    my $content = $row->{message}{content};
    return if ref $content eq 'ARRAY' && grep { ref $_ eq 'HASH' && ($_->{type} // '') eq 'tool_result' } @$content;
    delete @$turn{qw(end broke)};
  } elsif ($type eq 'assistant' && ref $row->{message} eq 'HASH' && ref $row->{message}{content} eq 'ARRAY') {
    my $message = $row->{message};
    if ($row->{isApiErrorMessage}) {
      $turn->{broke} = join "\n", map { ref $_ eq 'HASH' ? $_->{text} // () : () } @{ $message->{content} };
      $turn->{end} = 1;
      return;
    }
    for my $part (@{ $message->{content} }) {
      next unless ref $part eq 'HASH';
      my $handback = ($part->{name} // '') eq 'SubagentHandback';
      my $words = $handback ? $part->{input}{message} : $part->{text};
      say_words($turn, $words);
      $turn->{end} = 1 if $handback || ($message->{stop_reason} // '') eq 'end_turn';
    }
  } elsif ($type eq 'item.completed' && ref $item eq 'HASH' && ($item->{type} // '') eq 'agent_message') {
    say_words($turn, $item->{text});
  } elsif ($type eq 'error' || $type eq 'turn.failed') {
    $turn->{reason} = $type eq 'error' ? $row->{message} : ref $row->{error} eq 'HASH' ? $row->{error}{message} : $row->{error};
  } elsif ($type eq 'thread.started' || ($row->{event} // '') eq 'init') {
    delete @$turn{qw(reason deltas spoken)};
  } elsif (ref $row->{step_update} eq 'HASH') {
    my $step = $row->{step_update};
    return unless ($step->{step_type} // '') eq 'agent_response';
    my $index = $step->{step_index} // 0;
    $turn->{deltas}{$index} .= $step->{text_delta} // '';
    if (($step->{state} // '') eq 'DONE') {
      say_words($turn, delete $turn->{deltas}{$index});
      $turn->{spoken} = 1;
    }
  } elsif (($row->{event} // '') eq 'result' && ref $row->{result} eq 'HASH') {
    my $result = $row->{result};
    $turn->{reason} = $result->{error};
    say_words($turn, $result->{response}) unless $turn->{spoken};
  }
}

sub read_stream {
  my ($turn, $path) = @_;
  open my $in, '<:raw', $path or return;
  seek $in, $turn->{offset}, 0;
  while (defined(my $line = <$in>)) {
    my $row = json $line;
    last if ref $row ne 'HASH' && $line !~ /\n\z/;
    $turn->{offset} = tell $in;
    event($turn, $row) if ref $row eq 'HASH';
  }
}

# A filed answer may end a Claude job before its final handback arrives.
sub filed {
  my $job = shift or return;
  my $facts = json text_file('.kiln/facts.json');
  return unless ref $facts eq 'HASH' && ref $facts->{answers} eq 'ARRAY';
  return (grep { ($_->{name} // '') eq $job } @{$facts->{answers}})[0];
}

sub observations {
  my $record = shift;
  my ($role, $answer) = @$record{qw(role answer)};
  if ($role eq 'checker') {
    show($answer->{ran});
    show($_->{observation}) for @{ $answer->{found} };
    show("$_->{finding}: $_->{reason}") for @{ $answer->{tried} };
    show("Not tried $_->{promise}. $_->{reason}") for @{ $answer->{untried} };
  } else {
    for my $item (@{ $answer->{outcomes} }) {
      my $result = $role eq 'prover' ? ($item->{result} =~ s/_/ /gr) : $item->{moment};
      show("$item->{promise} ($result). $item->{observation}");
    }
  }
}

# A pane ends with its worker, whatever he found: the story tells it, and the files keep it. Only what needs the person may call them.
sub follow {
  my ($title, $path, $job) = @_;
  $title = printable $title;
  print "\e]2;$title\e\\";
  state('working');
  print "\e[1m$title\e[22m\n";
  my ($call) = $path =~ m{\A(.*(?:^|[/\\])\.kiln[/\\]calls[/\\][^/\\]+)\.jsonl\z};
  my %turn = (offset => 0);
  while (1) {
    read_stream(\%turn, $path);
    my ($exit) = $call ? text_file("$call.exit") =~ /\A\s*(\d+)\s*\z/ : ();
    if (($exit // 0) >= 128 || !defined $exit && text_file('.kiln/status.md') =~ /^(?:Stopped:|Step: deliver, done)/m) {
      show('Stopped.');
      return;
    }
    if ($exit) {
      show(decode_utf8(text_file("$call.reason")) || $turn{reason} || "The call exited with code $exit.");
      last;
    }
    if (!$call || defined $exit) {
      my $record = filed $job;
      observations($record) if $record;
      # A Claude worker who still owes his answer is not finished when his turn ends.
      last if $record || defined $exit || $turn{end} && (!$job || $turn{broke});
    }
    sleep 1;
  }
  show($turn{broke});
  state('done');
}

sub hc {
  open my $in, '-|', 'hc', @_ or return;
  local $/;
  my $reply = <$in>;
  my $ok = close $in;
  return wantarray ? ($ok, json($reply // '')) : json($reply // '');
}

sub launch {
  my ($tab, $title, $path, $job) = @_;
  # The status keeps the id of Kiln's own terminal. After the left arrow, Claude Code's background service can carry another's.
  my ($id) = text_file('.kiln/status.md') =~ /^Herdr:\s*(t\w+)\s*$/m or return;
  $ENV{HC_TERMINAL_ID} = $id;
  my $own = hc('get', $id) || {};
  return unless ($own->{state} // '') eq 'live';
  my $labels = $own->{labels} || {};
  my $space = $labels->{'herdr.space'} or return;
  my $step = "kiln-$id-$tab";
  my ($pane, @command) = ($step);
  if ($tab eq 'kiln') {
    $step = $labels->{'herdr.tab'} or return;
    @command = ('tail', '-n', '+1', '-F', '.kiln/story.md');
  } elsif ($tab eq 'room' && defined $title) {
    $pane = $step = "kiln-$title-room";
    @command = ('claude', 'attach', $title);
  } elsif ($tab =~ /\A(?:plan|build|proof)\z/ && defined $path) {
    my $label = substr join('-', lc($title) =~ /[a-z0-9]+/g), 0, 23;
    my $key = substr sha256_hex(encode_utf8(join "\t", $id, $tab, $path, $job // '')), 0, 8;
    $pane = join '-', grep { length } $label, $key;
    @command = ($^X, abs_path($0), '--show', $title, $path, defined $job ? $job : ());
  } else {
    return;
  }
  my ($started) = hc('run', '--bg', '--rm', '--no-notify', '--name', $pane,
    '--label', "herdr.space=$space", '--label', "herdr.tab=$step", '--', @command);
  print "in view $pane\n" if $started || ((hc('get', $pane) || {})->{state} // '') eq 'live';
}

my ($mode, @args) = map { decode_utf8 $_ } @ARGV;
exit unless defined $mode;
$mode eq '--show' ? follow(@args) : launch($mode, @args);
