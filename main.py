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
