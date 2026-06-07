Write-Host "Welcome Dr. Boris Khalfin. System is up and running." -ForegroundColor Cyan
Write-Host "All mice are fine." -ForegroundColor Green
Set-Location C:\

function Clear-Smart {
    Clear-Host
    $os = Get-CimInstance Win32_OperatingSystem
    $ram = Get-CimInstance Win32_PhysicalMemory | Measure-Object -Property Capacity -Sum
    $ramGb = [Math]::Round($ram.Sum / 1GB, 1)
    
    Write-Host "=========================================" -ForegroundColor Gray
    Write-Host " System: " -NoNewline; Write-Host $os.Caption -ForegroundColor Cyan
    Write-Host " Memory: " -NoNewline; Write-Host "$ramGb GB RAM" -ForegroundColor Green
    Write-Host " Time:  " -NoNewline; Write-Host (Get-Date -Format "dd.MM.yyyy HH:mm:ss") -ForegroundColor Yellow
    Write-Host " Mice are fine, no support needed." -ForegroundColor Red
    Write-Host "=========================================" -ForegroundColor Gray
}
Set-Alias -Name cls -Value Clear-Smart

function Google-Search ($query) {
    if ($query) {
        Start-Process "https://www.google.com/search?q=$query"
    } else {
        Write-Host "Введите поисковый запрос, например: g 'winget ошибки'" -ForegroundColor Red
    }
}
Set-Alias -Name google -Value Google-Search

function Prompt {
    $time = Get-Date -Format "HH:mm:ss"
    Write-Host "[$time] " -ForegroundColor DarkGray -NoNewline
    Write-Host (Get-Location) -ForegroundColor Cyan -NoNewline
    return " ❯ "
}

Import-Module PSReadLine
Set-PSReadLineOption -PredictionSource History
Set-PSReadLineOption -PredictionViewStyle InlineView

#====================IP DETECT

function Get-IPInfo ($target) {
    if (!$target) {
        # Если адрес не указан, показываем наш внешний IP
        Invoke-RestMethod "https://ipinfo.io/json"
    } else {
        # Если адрес указан, проверяем его (домен или чужой IP)
        Invoke-RestMethod "https://ipinfo.io/$target/json"
    }
}
Set-Alias -Name ip -Value Get-IPInfo

#====================UNTAR

function Extract-Archive ($file) {
    if (Test-Path $file) {
        Expand-Archive -Path $file -DestinationPath ./ -Force
        Write-Host "Файл $file успешно распакован в текущую папку!" -ForegroundColor Green
    } else {
        Write-Host "Файл не найден." -ForegroundColor Red
    }
}
Set-Alias -Name untar -Value Extract-Archive

#===================GENPASS

function New-SecurePassword ($length = 16) {
    $chars = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789!@#$%^&*"
    $password = -join ((1..$length) | ForEach-Object { $chars[(Get-Random -Maximum $chars.Length)] })
    # Выводим на экран и автоматически копируем в буфер обмена Windows!
    $password | clip
    Write-Host "Сгенерирован пароль: " -NoNewline; Write-Host $password -ForegroundColor Cyan
    Write-Host "[Скопирован в буфер обмена]" -ForegroundColor Gray
}
Set-Alias -Name genpass -Value New-SecurePassword

#===================DISK usage

function Get-DiskUsage {
    Write-Host "Measuring your folders..." -ForegroundColor Gray
    Get-ChildItem -Directory -ErrorAction SilentlyContinue | ForEach-Object {
        $dir = $_
        # Считаем вес всех файлов внутри папки, игнорируя системные ошибки доступа
        $size = (Get-ChildItem $dir.FullName -Recurse -File -ErrorAction SilentlyContinue | 
                 Measure-Object -Property Length -Sum).Sum
        
        if ($size -eq $null) { $size = 0 }
        
        [PSCustomObject]@{
            "Имя папки"  = $dir.Name
            "Размер (МБ)" = [Math]::Round($size / 1MB, 2)
        }
    } | Sort-Object "Размер (МБ)" -Descending | Out-GridView -Title "Анализ дискового пространства"
}
Set-Alias -Name disk -Value Get-DiskUsage