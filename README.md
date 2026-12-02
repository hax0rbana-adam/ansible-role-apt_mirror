A simple role to mirror apt repositories in a way that is apt-aware and will
minimize bandwidth for both you and the upstream repo.

**Note**: An apt repo is just a web server serving up static files in a
particular directory structure. Any web server will do (Nginx, Apache, etc.).

The expectation is that this will run on some machine other than your apt repo.
This is because a partial download on your apt server itself could leave your
repo in an inconsistent state. That's why it runs on another machine and only
gets `rsync`ed over after a successful copy.

It's also expected that the user who will be running this service already has
passwordless SSH access to your apt repo, and will already be set up to trust
the SSH host keys. This may be with SSH user certs and SSH host certificates,
it could be with SSH keys and known_hosts entries.

Because this mirrors the files in the same directory structure, it does not
need to rewrite the Packages files, nor the Release file. This allows clients
to use the PGP key of the upstream apt repo. Your apt repo signing key is never
used to sign the mirror, which is very different than the paradigm of reprepro.

# Variables

See defaults/main.yml for the variables and an explanation as to what they do.
Or just look at the values in the examples below to get the gist of it.

# Examples
## Playbook
Here's an example of a playbook to install an apt repo on the local machine. It
does not require you have SSH running. This will use the defaults, which will
mirror the Smallstep repo.

```yaml
- hosts: localhost
  connection: local
  become: true
  roles:
    - role: hax0rbana_adam.apt_mirror
```

Below is an playbook to run this role on a remote host and mirror the apt repo
from InfluxData:

```yaml
- hosts: all
  remote_user: root
  roles:
    - role: hax0rbana_adam.apt_mirror
      apt_mirror_name: influxdata
      apt_mirror_key_url: https://repos.influxdata.com/influxdata-archive.key
      apt_mirror_key_checksum: "sha256:40557e261cdbdccac91a2dde474cbf101ef672661e64b211b711cc0b904d5dac"
      apt_mirror_host: repos.influxdata.com
      apt_mirror_root: /debian
      apt_mirror_dist: stable
      apt_mirror_repo_root: /var/www/html/influxdata
```

Using the InfluxData example above, your apt source lists would then be able
to be changed from:

```
deb [signed-by=/usr/share/keyrings/influxdata-archive.gpg] https://repos.influxdata.com/debian stable main
```

to something like this:

```
deb [signed-by=/usr/share/keyrings/influxdata-archive.gpg] https://repo.example.org/influxdata/debian stable main
```

That uses your copy of the repo to download the files, but all the trust is
still rooted in the influx data PGP key.

# Official repo location
All activity takes place on the official GitLab instance:
[https://gitlab.hax0rbana.org/public-repos/ansible/ansible-role-apt_mirror](https://gitlab.hax0rbana.org/public-repos/ansible/ansible-role-apt_mirror)

Any other hosting providers, such as GitHub.com and GitLab.com, are just mirrors
and we do not monitor the issue trackers over there.

# Support
## Matrix channel
You can also join our Matrix channel: #ansible:hax0rbana.org

This is a good place to ask questions or make requests without having to sign
up for another account.

# Contributing
See [contributor guidelines](CONTRIBUTING.md).

# License
This project is licensed under MIT License. See [LICENSE](LICENSE) for more details.
