@echo off
title Ollama Cloud Client
color 0A

echo ===================================================
echo   Ollama Cloud Client (Direct API Connection)
echo ===================================================
echo.

:: Set environment variables in CMD to pass context to PowerShell
set "SCRIPT_DIR=%~dp0"
set "AUTO_MODEL=%~1"

:: Execute PowerShell code hidden inside this file
powershell -NoProfile -ExecutionPolicy Bypass -Command "$c = [System.IO.File]::ReadAllText('%~f0'); iex $c.Substring($c.IndexOf('#' + 'PS_START'))"

if %errorlevel% neq 0 (
    echo.
    echo [!] An error occurred during execution.
)

echo.
echo ===================================================
echo Script completed. Press any key to close this window.
echo ===================================================
pause
exit /b

#PS_START
# =========================================================
#  OLLAMA CLOUD CLIENT (NO LOCAL EXE, NO ZIP)
# =========================================================

# Load or prompt for API Key from .env
$envFile = Join-Path $env:SCRIPT_DIR ".env"
$API_KEY = ""

if (Test-Path $envFile) {
    Get-Content $envFile | Foreach-Object {
        $line = $_.Trim()
        if ($line -match "^OLLAMA_API_KEY\s*=\s*(.*)$") {
            $API_KEY = $Matches[1].Trim()
            # Strip outer quotes if any
            $API_KEY = $API_KEY -replace "^['`"]|['`"]$"
        }
    }
}

if (-not $API_KEY) {
    Write-Host "===================================================" -ForegroundColor Yellow
    Write-Host "  Ollama Cloud API Key Setup" -ForegroundColor Yellow
    Write-Host "===================================================" -ForegroundColor Yellow
    Write-Host "To use Ollama Cloud models, you need an API key."
    Write-Host "You can get one from: https://ollama.com/settings/keys"
    Write-Host ""
    
    $inputKey = Read-Host "Please enter your Ollama Cloud API Key"
    if ($null -ne $inputKey -and $inputKey.Trim() -ne "") {
        $API_KEY = $inputKey.Trim()
        "OLLAMA_API_KEY=$API_KEY" | Out-File -FilePath $envFile -Encoding utf8
        Write-Host "[+] API Key saved to .env (this file is ignored by git)." -ForegroundColor Green
        Start-Sleep -Seconds 2
    } else {
        Write-Host "[!] API Key is required to connect to the cloud. Exiting..." -ForegroundColor Red
        exit 1
    }
}

$BASE_URL = "https://ollama.com/api"

$models = @(
    "gpt-oss:120b-cloud",
    "gemma4:31b-cloud",
    "gemma4:cloud",
    "minimax-m3:cloud"
)

function Start-CloudChat {
    param (
        [string]$Model
    )
    
    Write-Host ""
    Write-Host "===================================================" -ForegroundColor Cyan
    Write-Host " Chatting with: $Model" -ForegroundColor Cyan
    Write-Host " Type 'exit' or 'quit' to end the session." -ForegroundColor Cyan
    Write-Host "===================================================" -ForegroundColor Cyan
    Write-Host ""
    
    $messages = @()
    
    while ($true) {
        Write-Host "You: " -NoNewline -ForegroundColor Green
        $userInput = Read-Host
        
        if ($null -eq $userInput -or $userInput.Trim() -eq "") {
            continue
        }
        
        if ($userInput.Trim().ToLower() -eq "exit" -or $userInput.Trim().ToLower() -eq "quit") {
            Write-Host "Ending chat session..." -ForegroundColor Gray
            break
        }
        
        # Add message to history
        $messages += @{
            role = "user"
            content = $userInput
        }
        
        Write-Host "Ollama: " -NoNewline -ForegroundColor Cyan
        
        # Call the cloud API
        try {
            $headers = @{
                "Authorization" = "Bearer $API_KEY"
                "Content-Type"  = "application/json"
            }
            
            # Construct JSON body
            $bodyObj = @{
                model = $Model
                messages = $messages
                stream = $false
            }
            $bodyJson = ConvertTo-Json -InputObject $bodyObj -Depth 10 -Compress
            
            # Print a thinking status indicator
            Write-Host "[Thinking...]" -NoNewline -ForegroundColor Gray
            
            # Run request
            $response = Invoke-RestMethod -Uri "$BASE_URL/chat" -Method Post -Headers $headers -Body $bodyJson
            
            # Clear the "[Thinking...]" text by printing carriage return
            Write-Host "`rOllama: " -NoNewline -ForegroundColor Cyan
            
            $reply = $response.message.content
            Write-Host $reply -ForegroundColor White
            Write-Host ""
            
            # Add assistant response to history
            $messages += @{
                role = "assistant"
                content = $reply
            }
        } catch {
            Write-Host "`r[!] Error: $_" -ForegroundColor Red
            # Remove the last user message from history if the request failed
            if ($messages.Length -gt 0) {
                $messages = $messages[0..($messages.Length - 2)]
            }
            Write-Host ""
        }
    }
}

# Main Execution Flow
if ($env:AUTO_MODEL -and ($models -contains $env:AUTO_MODEL)) {
    # If a specific model was passed, go directly to chat
    Start-CloudChat -Model $env:AUTO_MODEL
} else {
    # Main menu loop
    while ($true) {
        Clear-Host
        Write-Host "===================================================" -ForegroundColor Cyan
        Write-Host "  Ollama Cloud Client (Direct API Connection)" -ForegroundColor Cyan
        Write-Host "===================================================" -ForegroundColor Cyan
        Write-Host ""
        Write-Host "Please select an option:" -ForegroundColor Yellow
        
        for ($i = 0; $i -lt $models.Length; $i++) {
            Write-Host "$($i + 1)) Chat with $($models[$i])" -ForegroundColor Green
        }
        Write-Host "$($models.Length + 1)) Run all models in separate windows" -ForegroundColor Green
        Write-Host "$($models.Length + 2)) Exit" -ForegroundColor Red
        Write-Host ""
        
        $choice = Read-Host "Select an option (1-$($models.Length + 2))"
        $choiceInt = 0
        
        if ([int]::TryParse($choice, [ref]$choiceInt)) {
            if ($choiceInt -ge 1 -and $choiceInt -le $models.Length) {
                $selectedModel = $models[$choiceInt - 1]
                Start-CloudChat -Model $selectedModel
                Write-Host "Press Enter to return to the menu..."
                Read-Host | Out-Null
            } elseif ($choiceInt -eq ($models.Length + 1)) {
                Write-Host "Starting all models in separate windows..." -ForegroundColor Cyan
                foreach ($m in $models) {
                    $batPath = Join-Path $env:SCRIPT_DIR "run.bat"
                    Start-Process cmd.exe -ArgumentList "/c `"`"$batPath`" `"$m`"`"" -WorkingDirectory $env:SCRIPT_DIR
                }
                Write-Host "Windows launched. Press Enter to return to the menu..."
                Read-Host | Out-Null
            } elseif ($choiceInt -eq ($models.Length + 2)) {
                break
            }
        }
    }
}
