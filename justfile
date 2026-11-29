prefix := "/usr/local"
pkgname := "movie-rename"

build:
    cargo build --release --target x86_64-unknown-linux-musl

build-debug:
    cargo build

clean:
    cargo clean
    rm -f *.tar.gz

install: build
    install -Dm755 target/release/{{ pkgname }} {{ prefix }}/bin/{{ pkgname }}
    install -Dm644 {{ pkgname }}.1 {{ prefix }}/man/man1/{{ pkgname }}.1

uninstall:
    rm -f {{ prefix }}/bin/{{ pkgname }}
    rm -f {{ prefix }}/man/man1/{{ pkgname }}.1

conf_tag := `cat Cargo.toml | sed -rn 's/^version = "(.+)"$$/\1/p'`
last_tag := `git describe --tags --abbrev=0`
bumped := `git log -1 --pretty=%B | grep "build: Bumped version to " | wc -l`
tag:
    #!/bin/sh
    if [ "{{ conf_tag }}" != "{{ last_tag }}" ] && [ "{{ bumped }}" = "1" ]; then
        git tag "{{ conf_tag }}" -m "Version {{ conf_tag }}"
    fi

aur: build
    tar --transform 's/.*\///g' -czf {{ pkgname }}.tar.gz \
    target/x86_64-unknown-linux-musl/release/{{ pkgname }} target/autocomplete/* target/man/*

gh_token := `cat ~/.config/github_token`
release: aur
    gh release create "{{ last_tag }}" \
        --notes "$(git-cliff --latest --github-token {{ gh_token }})" \
        "{{ pkgname }}.tar.gz"
    just clean
