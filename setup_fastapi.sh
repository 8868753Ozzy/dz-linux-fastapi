#!/bin/bash

# Цвета для вывода (для macOS)
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Функция для вывода сообщений
print_message() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_step() {
    echo -e "${BLUE}[STEP]${NC} $1"
}

# Очистка экрана для лучшей читаемости
clear

# Приветствие
echo "========================================="
echo "   FastAPI Project Setup for macOS"
echo "========================================="
echo ""

# Проверка наличия Python 3
print_step "1. Проверка установки Python 3..."
if ! command -v python3 &> /dev/null; then
    print_error "Python 3 не установлен!"
    print_message "Установите Python 3 одним из способов:"
    echo "  1. Скачайте с https://www.python.org/downloads/"
    echo "  2. Или через Homebrew: brew install python3"
    exit 1
fi
PYTHON_VERSION=$(python3 --version)
print_message "Найден: $PYTHON_VERSION"

# Проверка наличия pip3
print_step "2. Проверка установки pip3..."
if ! command -v pip3 &> /dev/null; then
    print_warning "pip3 не найден, пытаемся установить..."
    python3 -m ensurepip --upgrade
    if [ $? -ne 0 ]; then
        print_error "Не удалось установить pip3"
        exit 1
    fi
fi
print_message "pip3 найден"

# Настройка переменных
PROJECT_NAME="fastapi_project"
PROJECT_PATH="$HOME/Desktop/$PROJECT_NAME"

print_step "3. Настройка проекта..."
print_message "Имя проекта: $PROJECT_NAME"
print_message "Путь проекта: $PROJECT_PATH"

# Проверка существования директории
if [ -d "$PROJECT_PATH" ]; then
    print_warning "Директория $PROJECT_NAME уже существует на рабочем столе."
    read -p "Хотите удалить её и создать заново? (y/n): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        print_message "Удаляем существующую директорию..."
        rm -rf "$PROJECT_PATH"
    else
        print_message "Работа скрипта прервана пользователем."
        exit 0
    fi
fi

# Создание основной директории
print_step "4. Создание директории проекта..."
mkdir -p "$PROJECT_PATH"
print_message "Директория создана: $PROJECT_PATH"

# Переход в директорию проекта
cd "$PROJECT_PATH" || exit 1
print_message "Перешли в: $(pwd)"

# Создание виртуального окружения
print_step "5. Создание виртуального окружения..."
python3 -m venv venv

if [ ! -d "venv" ]; then
    print_error "Не удалось создать виртуальное окружение"
    exit 1
fi
print_message "Виртуальное окружение создано"

# Активация виртуального окружения для macOS
print_step "6. Активация виртуального окружения..."
source venv/bin/activate

# Проверка активации
if [ -z "$VIRTUAL_ENV" ]; then
    print_error "Не удалось активировать виртуальное окружение"
    print_message "Попробуйте активировать вручную: source venv/bin/activate"
    exit 1
fi
print_message "Виртуальное окружение активировано: $VIRTUAL_ENV"

# Обновление pip
print_step "7. Обновление pip..."
pip3 install --upgrade pip

# Создание файла requirements.txt
print_step "8. Создание requirements.txt..."
cat > requirements.txt << EOF
fastapi==0.104.1
uvicorn[standard]==0.24.0
pydantic==2.5.0
EOF

print_message "Содержимое requirements.txt:"
cat requirements.txt

# Установка зависимостей
print_step "9. Установка зависимостей..."
print_message "Это может занять несколько минут..."
if pip3 install -r requirements.txt; then
    print_message "✅ Зависимости успешно установлены"
else
    print_error "❌ Ошибка при установке зависимостей"
    exit 1
fi

# Создание структуры директорий
print_step "10. Создание структуры проекта..."
mkdir -p static logs
print_message "✅ Созданы директории: static/, logs/"

# Создание улучшенного main.py
print_step "11. Создание main.py..."
cat > main.py << 'EOF'
from fastapi import FastAPI, Request
from fastapi.staticfiles import StaticFiles
from fastapi.responses import JSONResponse
import logging
from datetime import datetime
from pathlib import Path

# Настройка логирования
log_dir = Path("logs")
log_dir.mkdir(exist_ok=True)

logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(name)s - %(levelname)s - %(message)s',
    handlers=[
        logging.FileHandler('logs/app.log'),
        logging.StreamHandler()
    ]
)

logger = logging.getLogger(__name__)

# Создание приложения FastAPI
app = FastAPI(
    title="FastAPI Project",
    description="Автоматически созданное FastAPI приложение на macOS",
    version="1.0.0"
)

# Монтирование статических файлов (если они есть)
static_dir = Path("static")
if static_dir.exists():
    app.mount("/static", StaticFiles(directory="static"), name="static")

@app.get("/")
async def root():
    """Главный эндпоинт"""
    logger.info("Корневой эндпоинт вызван")
    return {
        "message": "Hello, FastAPI! 🚀",
        "timestamp": datetime.now().isoformat(),
        "status": "running"
    }

@app.get("/health")
async def health_check():
    """Проверка здоровья приложения"""
    return {
        "status": "healthy",
        "timestamp": datetime.now().isoformat(),
        "python_version": "3.x"
    }

@app.get("/info")
async def info():
    """Информация о приложении"""
    return {
        "app_name": "FastAPI Project",
        "platform": "macOS",
        "environment": "development",
        "endpoints": ["/", "/health", "/info", "/docs", "/redoc"]
    }

@app.exception_handler(404)
async def not_found_handler(request: Request, exc):
    """Обработчик 404 ошибок"""
    logger.warning(f"404 Not Found: {request.url}")
    return JSONResponse(
        status_code=404,
        content={"message": "Endpoint not found", "path": str(request.url)}
    )

if __name__ == "__main__":
    import uvicorn
    print("\n" + "="*50)
    print("🚀 Запуск FastAPI приложения")
    print("="*50)
    print(f"📁 Директория проекта: {Path.cwd()}")
    print(f"🌐 Локальный адрес: http://127.0.0.1:8000")
    print(f"📚 Документация: http://127.0.0.1:8000/docs")
    print(f"🔄 Альтернативная документация: http://127.0.0.1:8000/redoc")
    print("="*50)
    print("Для остановки сервера нажмите Ctrl+C\n")
    
    uvicorn.run(
        "main:app",
        host="127.0.0.1",
        port=8000,
        reload=True,
        log_level="info"
    )
EOF

print_message("✅ main.py создан")

# Создание README
print_step "12. Создание README.md..."
cat > README.md << EOF
# FastAPI Project

## Описание
Автоматически созданное FastAPI приложение

## Запуск

### Активация виртуального окружения
\`\`\`bash
source venv/bin/activate
\`\`\`

### Запуск сервера
\`\`\`bash
python3 main.py
# или
uvicorn main:app --reload
\`\`\`

## Доступные эндпоинты
- \`GET /\` - главная страница
- \`GET /health\` - проверка здоровья
- \`GET /info\` - информация о приложении
- \`GET /docs\` - Swagger документация
- \`GET /redoc\` - ReDoc документация

## Используемые технологии
- FastAPI
- Uvicorn
- Pydantic

## Создано автоматически
Дата создания: $(date)
EOF

print_message("✅ README.md создан")

# Создание .gitignore
print_step "13. Создание .gitignore..."
cat > .gitignore << EOF
# Виртуальное окружение
venv/
env/
ENV/

# Python
__pycache__/
*.py[cod]
*$py.class
*.so
.Python

# Логи
logs/
*.log

# IDE
.vscode/
.idea/
*.swp
*.swo

# OS
.DS_Store
Thumbs.db

# Переменные окружения
.env
.env.local
EOF

print_message("✅ .gitignore создан")

# Проверка порта 8000 (для macOS)
print_step "14. Проверка доступности порта 8000..."
if lsof -Pi :8000 -sTCP:LISTEN -t >/dev/null 2>&1; then
    print_warning "⚠️  Порт 8000 уже занят!"
    PORT_PID=$(lsof -ti:8000)
    print_message "Процесс с PID $PORT_PID использует порт 8000"
    read -p "Хотите остановить этот процесс? (y/n): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        kill -9 $PORT_PID
        print_message "✅ Процесс остановлен"
    else
        print_warning "Сервер не может быть запущен на порту 8000"
        exit 0
    fi
else
    print_message "✅ Порт 8000 свободен"
fi

# Итоговая информация
echo ""
echo "========================================="
print_message "✅ Установка успешно завершена!"
echo "========================================="
echo ""
echo "📊 Статистика:"
echo "   • Директория проекта: $PROJECT_PATH"
echo "   • Виртуальное окружение: активировано"
echo "   • Установлено пакетов: $(pip3 list | wc -l)"
echo ""
echo "🎯 Что дальше:"
echo "   1. Сервер будет запущен автоматически"
echo "   2. Откройте в браузере: http://127.0.0.1:8000"
echo "   3. Для просмотра документации: http://127.0.0.1:8000/docs"
echo "   4. Для остановки сервера: Ctrl+C"
echo "   5. Для повторного запуска: cd $PROJECT_PATH && source venv/bin/activate && python3 main.py"
echo ""
echo "========================================="

# Запуск приложения
print_step "15. Запуск FastAPI сервера..."
python3 main.pychmod +x ~/Desktop/setup_fastapi.sh
cd ~/Desktop
./setup_fastapi.sh

