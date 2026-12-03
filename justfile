# First pass — leave password login on (verify SSH key; keep a second session open).
harden-1:
    ansible-playbook -i ansible/inventory.yml ansible/hardening.yml --skip-tags ssh_disable_password

# Second pass — full hardening, including PasswordAuthentication no.
harden-2:
    ansible-playbook -i ansible/inventory.yml ansible/hardening.yml

# Public key from ansible/files/admin.pub on root, all blog hosts.
root-ssh-key:
    ansible-playbook -i ansible/inventory.yml ansible/root_ssh.yml

# Must match ansible/inventory.yml (blog-dev, blog-test, blog-staging, blog-prod).
blog_dev_ip := "192.168.1.100"
blog_test_ip := "192.168.1.222"
blog_staging_ip := "192.168.1.143"
blog_prod_ip := "192.168.1.154"

# Default target for SSH checks below.
host := blog_prod_ip

# Root with a password. Must be refused (no password prompt).
ssh-root-password:
    ssh -o PreferredAuthentications=password -o PubkeyAuthentication=no root@{{host}}

# Root with a public key. Must be refused after hardening.
ssh-root-key:
    ssh -o PreferredAuthentications=publickey root@{{host}}

# admin account. Must get a shell (e.g. just ssh-admin blog_prod_ip).
ssh-admin host=host:
    ssh admin@{{host}}

# Deploy site.yml on all web hosts (each host gets its own group_vars).
site:
    ansible-playbook -i ansible/inventory.yml ansible/site.yml

# Task 3 — raport-floty.md on the control machine (ansible/).
fleet-report:
    ansible-playbook -i ansible/inventory.yml ansible/fleet-report.yml

fleet-report-no-prod:
    ansible-playbook -i ansible/inventory.yml ansible/fleet-report.yml --limit 'dev:test:staging'

# Deploy site.yml for one environment (--limit).
site-dev:
    ansible-playbook -i ansible/inventory.yml ansible/site.yml --limit dev

site-test:
    ansible-playbook -i ansible/inventory.yml ansible/site.yml --limit test

site-staging:
    ansible-playbook -i ansible/inventory.yml ansible/site.yml --limit staging

site-prod:
    ansible-playbook -i ansible/inventory.yml ansible/site.yml --limit prod

# Show rendered nginx drop-in on the VM (matches group_vars/all app_config_dest).
show-config-dev:
    ssh ubuntu@{{blog_dev_ip}} sudo cat /etc/nginx/conf.d/blog-app.conf

show-config-test:
    ssh ubuntu@{{blog_test_ip}} sudo cat /etc/nginx/conf.d/blog-app.conf

show-config-staging:
    ssh ubuntu@{{blog_staging_ip}} sudo cat /etc/nginx/conf.d/blog-app.conf

show-config-prod:
    ssh ubuntu@{{blog_prod_ip}} sudo cat /etc/nginx/conf.d/blog-app.conf