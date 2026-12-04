function boot-errors
    printf '[Manager]\nShowStatus=error\n' | sudo tee /etc/systemd/system.conf.d/99-boot-status.conf
end
