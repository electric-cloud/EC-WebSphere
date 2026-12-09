use strict;
use warnings;
use LWP::UserAgent;

$| = 1;

$ENV{PERL_LWP_SSL_VERIFY_HOSTNAME} = 0;
my $url = 'https://localhost:9443/ibm/console';
# The test server uses a self-signed certificate: verify neither host name nor chain (current IO::Socket::SSL
# rejects it even with PERL_LWP_SSL_VERIFY_HOSTNAME=0). Wait at most 30 min instead of forever.
my $ua = LWP::UserAgent->new(ssl_opts => { verify_hostname => 0, SSL_verify_mode => 0 }, timeout => 30);
my $deadline = time() + 30 * 60;

my $done = 0;
print "will wait until app server is up\n";
while (!$done) {
    die "App server did not come up at $url within 30 min\n" if time() > $deadline;
    my $resp = $ua->get($url);
    my $code = $resp->code();
    print $resp->decoded_content();
    print "Code: $code\n";
    if ($resp->code() eq '404') {
        $done = 1;
        last;
    }
    sleep 10;
}

exit 0;
