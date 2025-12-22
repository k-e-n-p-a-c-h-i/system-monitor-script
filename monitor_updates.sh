#!/bin/bash

# Этот скрипт отслеживает обновления указанных пакетов и статус сервисов на Ubuntu/Debian (используя apt и systemd).
# Список элементов хранится в файле, переданном первым аргументом. Формат списка:
# - Для пакетов: просто имя пакета (например, nginx)
# - Для сервисов: имя сервиса с суффиксом .service (например, nginx.service)
# Скрипт генерирует отчёт в файле, переданном вторым аргументом, добавляя информацию с timestamp.
# Рекомендуется запускать скрипт еженедельно через cron (например, 0 0 * * 0 /path/to/script.sh /path/to/list.txt /path/to/report.txt)

if [ $# -ne 2 ]; then
    echo "Usage: $0 <list_file> <report_file>"
    exit 1
fi

LIST_FILE="$1"
REPORT_FILE="$2"

if [ ! -f "$LIST_FILE" ]; then
    echo "Error: List file $LIST_FILE does not exist."
    exit 1
fi

# Обновляем список пакетов (требует прав root, рекомендуется запускать с sudo)
sudo apt update > /dev/null 2>&1

# Текущая дата и время
CURRENT_DATE=$(date +"%Y-%m-%d %H:%M:%S")

# Добавляем заголовок отчёта
echo "=== Weekly Report - $CURRENT_DATE ===" >> "$REPORT_FILE"

# Читаем список и обрабатываем каждый элемент
while IFS= read -r item; do
    if [ -z "$item" ]; then
        continue  # Пропускаем пустые строки
    fi
    
    if [[ "$item" == *.service ]]; then
        # Это сервис: проверяем статус
        STATUS=$(sudo systemctl status "$item" --no-pager -l 2>/dev/null)
        if [ $? -eq 0 ]; then
            echo "Service: $item" >> "$REPORT_FILE"
            echo "$STATUS" >> "$REPORT_FILE"
        else
            echo "Service: $item - Not found or error" >> "$REPORT_FILE"
        fi
    else
        # Это пакет: проверяем наличие обновлений
        UPDATE_INFO=$(apt list --upgradable 2>/dev/null | grep "^$item/")
        if [ -n "$UPDATE_INFO" ]; then
            echo "Package: $item - Update available: $UPDATE_INFO" >> "$REPORT_FILE"
        else
            echo "Package: $item - No updates available" >> "$REPORT_FILE"
        fi
    fi
    echo "" >> "$REPORT_FILE"  # Пустая строка для разделения
done < "$LIST_FILE"

echo "Report generation completed." >> "$REPORT_FILE"
echo "============================" >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"
