# System Monitor Script

Bash-скрипт для мониторинга обновлений пакетов и статуса systemd-сервисов на Ubuntu/Debian.

## Описание

Скрипт отслеживает:
- Доступны ли обновления для указанных пакетов (через apt)
- Текущий статус указанных systemd-сервисов (через systemctl)

Список проверяемых элементов хранится в отдельном текстовом файле.  
Результаты проверки записываются в файл-отчёт с меткой времени.  

Скрипт предназначен для периодического запуска (рекомендуется еженедельно через cron).

### Формат списка элементов
- Пакеты — просто имя пакета, например:  
  nginx  
  apache2
- Сервисы — имя юнита с суффиксом `.service`, например:  
  nginx.service  
  ssh.service

Пустые строки и строки с `#` игнорируются.

## Требования
- ОС: Ubuntu или Debian (или любой дистрибутив с apt и systemd)
- Права root для apt update и systemctl status (запускайте с sudo)

## Установка
1. Сохраните скрипт, например, как /usr/local/bin/monitor_updates.sh
2. Сделайте исполняемым:
   chmod +x /usr/local/bin/monitor_updates.sh

## Использование
sudo monitor_updates.sh <путь_к_списку> <путь_к_отчёту>

Пример:
sudo monitor_updates.sh /etc/monitor/list.txt /var/log/system-monitor/report.txt

### Пример файла списка (list.txt)
nginx
apache2
nginx.service
ssh.service
postgresql.service

### Автоматизация через cron
Добавьте в crontab root-пользователя (sudo crontab -e):
# Еженедельно по воскресеньям в 00:00
0 0 * * 0 /usr/local/bin/monitor_updates.sh /etc/monitor/list.txt /var/log/monitor_updates/report.txt

## Автор
k-e-n-p-a-c-h-i  
GitHub: https://github.com/k-e-n-p-a-c-h-i

## Лицензия
Этот проект распространяется под лицензией MIT. Подробности см. в файле LICENSE.
