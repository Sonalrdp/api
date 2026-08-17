# Ollama Cloud Client (No Install, No ZIP)

An ultra-lightweight, 100% portable batch and PowerShell script to interact with **Ollama Cloud Models** directly via the Ollama Cloud API. 

## Features
- **Zero Installation**: No installer or local background services (`ollama serve`) needed.
- **Zero ZIP downloads**: No binaries or files are downloaded to your computer.
- **No Registry Pollution**: Environment variables are set only at the process level and disappear when the window is closed.
- **Interactive Chat**: Includes an interactive command-line chat interface.
- **Multi-Window Support**: Open multiple models in separate windows at the same time.

## How to Use
1. **Download the Repository** (or just the `run.bat` file).
2. **Double-click `run.bat`** to start.
3. **Set Up API Key**: On the first run, the script will ask for your Ollama Cloud API Key. 
   - Get your API Key from [Ollama Settings Keys](https://ollama.com/settings/keys).
   - The key is saved locally in `.env` (which is automatically ignored by Git using `.gitignore` so you don't leak your key).
4. **Select a Model** from the menu and start chatting!

## Supported Cloud Models
- `gpt-oss:120b-cloud`
- `gemma4:31b-cloud`
- `gemma4:cloud`
- `minimax-m3:cloud`

## License
MIT License
