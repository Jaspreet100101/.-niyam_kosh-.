function boot-verbose
    printf '[Manager]\nShowStatus=yes\n' | sudo tee /etc/systemd/system.conf.d/99-boot-status.conf
end
