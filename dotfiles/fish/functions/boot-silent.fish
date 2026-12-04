function boot-silent
    printf '[Manager]\nShowStatus=no\n' | sudo tee /etc/systemd/system.conf.d/99-boot-status.conf
end
