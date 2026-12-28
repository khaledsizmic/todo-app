from dotenv import load_dotenv
load_dotenv()

from kirak import create_kirak_app

from src import register

# Every setting (modules, CORS, routes, assets_path, ...) is in kirak.json, which Kirak
# reads from the directory the app is started in: this one.
app = create_kirak_app(
    models_path="./models/",
    on_kirak_ready=register,
)
