# Nasiko Java replay for Smol Chat Offline

## Restore the code

Extract the ZIP and run these commands from the extracted directory.

    git clone https://github.com/Nasiko-Labs/nasiko.git nasiko
    git -C nasiko switch --detach f9ad869d9940d1dd9fbf225612186bcc5df066e9
    git -C nasiko apply --check ../nasiko-java-eval.patch
    git -C nasiko apply ../nasiko-java-eval.patch
    git clone -b nasiko-jvm-eval smol-chat-offline.bundle smol-chat-offline

The app baseline is 9d6706d. The reference fix and regression tests are at dab096d.

## Test

With JDK 21 and Git installed, run `bash smoke-test.sh` from the extracted
directory. Each scenario uses a fresh copy of the app. The two new tests fail
on the baseline and pass with the reference fix. The verified-internet test
passes in both scenarios.

Run `cargo test -p nasiko-evals` from the patched Nasiko repository for its
Rust tests. See nasiko/docs/EVALS.md for setup and live replay. A model comparison
requires a working Nasiko server, Docker, and two priced router configurations.
The JVM smoke test does not make model calls or produce costs.
