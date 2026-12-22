#!/bin/bash
# Скрипт базовой настройки регистрации событий ИБ (auditd + rsyslog) для Linux / OpenScaler

echo "[1/3] Проверка и установка подсистемы аудита auditd..."
if command -v dnf &> /dev/null; then
    sudo dnf install -y audit rsyslog
elif command -v apt-get &> /dev/null; then
    sudo apt-get update && sudo apt-get install -y auditd rsyslog
fi

echo "[2/3] Настройка правил мониторинга критических файлов и привилегий..."
cat << 'EOF' | sudo tee /etc/audit/rules.d/security-monitoring.rules
# Мониторинг изменений учетных записей и паролей
-w /etc/passwd -p wa -k identity_changes
-w /etc/shadow -p wa -k identity_changes
-w /etc/group -p wa -k identity_changes

# Мониторинг конфигурации SSH и sudo
-w /etc/ssh/sshd_config -p wa -k sshd_config
-w /etc/sudoers -p wa -k sudoers_changes

# Аудит выполнения команд с повышенными привилегиями
-a always,exit -F arch=b64 -S execve -C uid!=euid -F euid=0 -k root_commands
EOF

echo "[3/3] Перезапуск служб регистрации событий..."
sudo augenrules --load
sudo systemctl enable --now auditd
sudo systemctl enable --now rsyslog

echo "Настройка регистрации событий ИБ завершена успешно."
