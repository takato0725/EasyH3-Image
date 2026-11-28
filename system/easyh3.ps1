# ============================================================
#  EasyH3 Image  -  MiniMax H3 Image かんたん導入ツール (試作 v0.3.2)
#  初回: ComfyUI + H3 Imageモデルを自動で用意 / 2回目以降: 起動だけ
# ============================================================

# ---------- 設定（必要なときだけ変更） ----------
# H3 Image本体: int8 = 21.0GB（標準） / w4a8 = 12.5GB（軽量・画質は要確認）
$DIT_TYPE        = "int8"
# テキストエンコーダー: nvfp4 = 15.7GB（標準） / int8 = 27.1GB
$TEXT_ENCODER    = "nvfp4"
# プロンプト自動強化用モデル（7.3GB）を入れるか（今の標準ワークフローでは使わないので $false）
$INSTALL_ENHANCER = $false
# ComfyUIを更新するか（H3 Image対応のため $true）
$UPDATE_COMFYUI  = $true
# 動作確認済みのComfyUI（0.46.0）に固定する。空にすると最新版のまま
$COMFY_COMMIT    = "5f0d863aa0c52425ff27d48747bc45f9ab83c454"
# 起動するポート番号（ほかのComfyUIと混ざらないよう専用にする）
$PORT            = 8190

$VERSION = "0.3.2"
# ------------------------------------------------

$ErrorActionPreference = "Stop"
$ProgressPreference    = "SilentlyContinue"
$Root    = Split-Path -Parent $PSScriptRoot          # EasyH3_Image フォルダ
$Sys     = $PSScriptRoot                              # system フォルダ
$Portable= Join-Path $Root "ComfyUI_portable"
$Py      = Join-Path $Portable "python_embeded\python.exe"
$Comfy   = Join-Path $Portable "ComfyUI"
$Marker  = Join-Path $Sys "installed.txt"
$Log     = Join-Path $Root "install_log.txt"
$Repo    = "Comfy-Org/MiniMax-H3-Image"
$PortableUrl = "https://github.com/comfyanonymous/ComfyUI/releases/latest/download/ComfyUI_windows_portable_nvidia.7z"
$SevenZipUrl = "https://www.7-zip.org/a/7zr.exe"
$LicenseUrl  = "https://huggingface.co/MiniMaxAI/MiniMax-H3-Image/resolve/main/LICENSE"
$ReportTo    = "X（旧Twitter）@ai_nontan_room のDM"

function Say($msg, $color = "White") { Write-Host $msg -ForegroundColor $color; Add-Content -Path $Log -Value ("[{0}] {1}" -f (Get-Date -Format "HH:mm:ss"), $msg) -Encoding UTF8 }
function Step($n, $msg) { Write-Host ""; Say ("==== [{0}] {1} ====" -f $n, $msg) "Cyan" }
function Fail($msg) {
    Say "" ; Say "エラー: $msg" "Red"
    Say "くわしい記録は install_log.txt にあります。もう一度ダブルクリックすると続きからやり直せます。" "Yellow"
    Read-Host "Enterキーで閉じます"; exit 1
}
function AskYes($msg) { $a = Read-Host "$msg (y/n)"; return ($a -match '^[yY]') }
function Run($exe, [string[]]$argv) {
    # 外部コマンドは標準エラーに進み具合を出すので、Stopにせずそのまま画面に流す
    Add-Content -Path $Log -Value ("  > {0} {1}" -f $exe, ($argv -join " ")) -Encoding UTF8
    $old = $ErrorActionPreference; $ErrorActionPreference = "Continue"
    & $exe @argv
    $code = $LASTEXITCODE; $ErrorActionPreference = $old
    if ($code -ne 0) { Fail "$([IO.Path]::GetFileName($exe)) が失敗しました（コード $code）" }
}

function Start-Comfy {
    Say "ComfyUIを起動します（http://127.0.0.1:$PORT）。初回は EasyH3_Image が自動で開きます。" "Green"
    Say "リアル版は、左の「ワークフロー」一覧から EasyH3_Image_リアル を開いてください。" "Green"
    Say "使っている間はこの黒い画面を閉じないでください。終了するときはこの画面を閉じます。" "Yellow"
    Set-Location $Portable
    & $Py -s (Join-Path $Comfy "main.py") --windows-standalone-build --port $PORT
    Read-Host "ComfyUIが終了しました。Enterキーで閉じます"
    exit 0
}

function Get-ModelFiles {
    $files = @()
    $files += @{ int8 = "diffusion_models/minimax_h3_image_pruned_int8_convrot.safetensors"; w4a8 = "diffusion_models/minimax_h3_image_pruned_w4a8.safetensors" }[$DIT_TYPE]
    $files += @{ nvfp4 = "text_encoders/qwen3vl_32b_minimax_h3_nvfp4_awq.safetensors"; int8 = "text_encoders/qwen3vl_32b_minimax_h3_int8_convrot.safetensors" }[$TEXT_ENCODER]
    $files += "vae/minimax_h3_image_vae_fp16.safetensors"
    if ($INSTALL_ENHANCER) { $files += "text_encoders/qwen3.5_9b_w4a8_gptq.safetensors" }
    return ,$files
}

function Apply-EasyH3Files {
    $files = Get-ModelFiles
    $wfDir = Join-Path $Comfy "user\default\workflows"; New-Item -ItemType Directory -Force $wfDir | Out-Null
    $dit = [IO.Path]::GetFileName($files[0]); $te = [IO.Path]::GetFileName($files[1])
    foreach ($src in Get-ChildItem (Join-Path $Sys "workflows") -Filter *.json) {
        $wf = Get-Content $src.FullName -Raw -Encoding UTF8
        $wf = $wf.Replace("minimax_h3_image_pruned_int8_convrot.safetensors", $dit).Replace("qwen3vl_32b_minimax_h3_nvfp4_awq.safetensors", $te)
        [IO.File]::WriteAllText((Join-Path $wfDir $src.Name), $wf, (New-Object Text.UTF8Encoding $false))
    }

    # 初回に EasyH3 のワークフローを自動で開く小さな拡張（ノードは追加しない）
    $ext = Join-Path $Comfy "custom_nodes\EasyH3_Autoload"
    if (Test-Path $ext) { Remove-Item $ext -Recurse -Force }
    Copy-Item (Join-Path $Sys "EasyH3_Autoload") $ext -Recurse -Force
    # ComfyUIの初期設定（日本語表示・最初のチュートリアル画面を出さない）。既にあれば触らない
    $settings = Join-Path $Comfy "user\default\comfy.settings.json"
    if (-not (Test-Path $settings)) {
        [IO.File]::WriteAllText($settings, '{"Comfy.Locale": "ja", "Comfy.TutorialCompleted": true}', (New-Object Text.UTF8Encoding $false))
    }
    # 動作確認用にComfyUIのバージョンを記録
    $verFile = Join-Path $Comfy "comfyui_version.py"
    if (Test-Path $verFile) { Say ("ComfyUIのバージョン: " + ((Get-Content $verFile | Select-String "__version__") -join "")) }
}

# ---------- 2回目以降は起動だけ（ツールが新しくなっていたら設定ファイルだけ更新） ----------
if (Test-Path $Marker) {
    if (-not ((Get-Content $Marker -Raw) -match ("^v" + [regex]::Escape($VERSION) + " "))) {
        Say "EasyH3 を v$VERSION に更新します（ワークフローと設定のみ。モデルの再ダウンロードはしません）" "Cyan"
        Apply-EasyH3Files
        $old = Get-Content $Marker -Raw
        Set-Content $Marker ("v{0} / updated {1} / {2}" -f $VERSION, (Get-Date), $old.Trim()) -Encoding UTF8
    }
    Start-Comfy
}

Write-Host "============================================" -ForegroundColor Magenta
Write-Host "   EasyH3 Image かんたん導入 (試作 v0.3.2)" -ForegroundColor Magenta
Write-Host "============================================" -ForegroundColor Magenta
Say "保存先: $Root"

# ---------- 1. 事前チェック ----------
Step 1 "パソコンのチェック"
if ($Root -match '[^\x21-\x7E\\:]') {
    Say "注意: フォルダの場所に日本語や空白が含まれています。動かない原因になることがあります。" "Yellow"
    Say "おすすめ: C:\EasyH3 や D:\EasyH3 のような英数字だけの場所に置いてください。" "Yellow"
    if (-not (AskYes "このまま続けますか？")) { exit 0 }
}
$smi = Get-Command nvidia-smi -ErrorAction SilentlyContinue
if (-not $smi) { Fail "NVIDIAのGPUドライバーが見つかりません。NVIDIA公式サイトから最新ドライバーを入れてください（AMD/IntelのGPUには未対応です）。" }
$gpu = (& nvidia-smi --query-gpu=name,memory.total --format=csv,noheader,nounits | Select-Object -First 1).Split(",")
$gpuName = $gpu[0].Trim(); $vramGB = [math]::Round([int]$gpu[1].Trim() / 1024, 1)
Say "GPU: $gpuName / VRAM $vramGB GB"
if ($vramGB -lt 11.5) {
    Say "注意: VRAMが12GB未満です。このツールは12〜16GB以上を想定しています。" "Yellow"
    if (-not (AskYes "それでも続けますか？")) { exit 0 }
}
$ramGB = [math]::Round((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1GB)
Say "メインメモリ: $ramGB GB"
if ($ramGB -lt 32) { Say "注意: メモリが32GB未満です。動いても生成がかなり遅くなる可能性があります。" "Yellow" }

$need = 5
$need += @{ int8 = 21; w4a8 = 13 }[$DIT_TYPE]
$need += @{ nvfp4 = 16; int8 = 28 }[$TEXT_ENCODER]
$need += 2
if ($INSTALL_ENHANCER) { $need += 8 }
$drive = (Get-Item $Root).PSDrive
$freeGB = [math]::Round($drive.Free / 1GB)
Say "必要な空き容量: 約 $need GB / いまの空き ($($drive.Name):): $freeGB GB"
if ((-not (Test-Path $Portable)) -and $freeGB -lt $need) { Fail "空き容量が足りません。" }
Say "ダウンロード量は合計 約 $($need - 3) GB です。回線によっては数時間かかります。途中で止まっても、もう一度ダブルクリックすれば続きから再開します。" "Yellow"

# ---------- 利用条件への同意 ----------
Step "!" "MiniMax H3 Image の利用条件"
$licFile = Join-Path $Root "LICENSE_MiniMax-H3-Image.txt"
$old = $ErrorActionPreference; $ErrorActionPreference = "Continue"
& curl.exe -sL --fail -o $licFile $LicenseUrl
$ErrorActionPreference = $old
if (Test-Path $licFile) { Say "ライセンス全文を保存しました: LICENSE_MiniMax-H3-Image.txt" } else { Say "ライセンス全文: $LicenseUrl" }
Write-Host ""
Write-Host "このツールが使う MiniMax H3 Image は、次の条件で使えます（要点・全文はライセンスファイル）。" -ForegroundColor Yellow
Write-Host " ・EU、イギリス、韓国、アメリカでは利用できません。" -ForegroundColor Yellow
Write-Host " ・法律に反する使い方、他人の権利（著作権・肖像権など）を侵害する使い方はできません。" -ForegroundColor Yellow
Write-Host " ・本人の同意なく他人になりすますこと、未成年を傷つける内容、嫌がらせ・差別・" -ForegroundColor Yellow
Write-Host "   偽情報の拡散・軍事目的などに使うことはできません。" -ForegroundColor Yellow
Write-Host " ・作った画像をネットに公開するときは、AI生成であることをはっきり表示してください。" -ForegroundColor Yellow
Write-Host " ・作った画像を、ほかのAIモデル（H3 Image以外）の学習に使うことはできません。" -ForegroundColor Yellow
Write-Host " ・年間売上100万ドル超の方、他人向けのサービスとして提供する場合は MiniMax の許可が必要です。" -ForegroundColor Yellow
Write-Host " ・違反の報告先: $ReportTo" -ForegroundColor Yellow
Write-Host ""
if (-not (AskYes "上の条件とライセンスに同意して、インストールを始めますか？")) { Say "同意されなかったため終了します。"; Read-Host "Enterキーで閉じます"; exit 0 }
Add-Content -Path $Log -Value ("[{0}] 利用条件に同意" -f (Get-Date)) -Encoding UTF8

# ---------- 2. ComfyUI本体 ----------
Step 2 "ComfyUI（ポータブル版）の用意"
$dl = Join-Path $Sys "downloads"; New-Item -ItemType Directory -Force $dl | Out-Null
if (-not (Test-Path $Py)) {
    $SevenZip = Join-Path $dl "7zr.exe"
    if (-not (Test-Path $SevenZip)) { Say "展開ツール(7zr.exe)をダウンロード中..."; Run "curl.exe" @("-L", "--fail", "-o", $SevenZip, $SevenZipUrl) }
    $arc = Join-Path $dl "ComfyUI_windows_portable_nvidia.7z"
    Say "ComfyUIをダウンロード中（約1.9GB）..."
    Run "curl.exe" @("-L", "--fail", "-C", "-", "-o", $arc, $PortableUrl)
    Say "展開中...（数分かかります）"
    $tmp = Join-Path $dl "extract"; if (Test-Path $tmp) { Remove-Item $tmp -Recurse -Force }
    Run $SevenZip @("x", $arc, "-o$tmp", "-y")
    $inner = Get-ChildItem $tmp -Directory | Select-Object -First 1
    Move-Item $inner.FullName $Portable
    Remove-Item $tmp -Recurse -Force
    Remove-Item $arc -Force
} else { Say "ComfyUIは用意済みです。" }

if ($UPDATE_COMFYUI -and -not (Test-Path (Join-Path $Sys "updated.txt"))) {
    Step 3 "ComfyUIをH3 Image対応のバージョンに更新"
    Set-Location (Join-Path $Portable "update")
    Run $Py @("-s", ".\update.py", "..\ComfyUI\")
    Set-Location $Root
    if ($COMFY_COMMIT) { Run $Py @("-s", (Join-Path $Sys "pin_comfyui.py"), $Comfy, $COMFY_COMMIT) }
    Run $Py @("-s", "-m", "pip", "install", "--no-warn-script-location", "-r", (Join-Path $Comfy "requirements.txt"))
    Set-Content (Join-Path $Sys "updated.txt") (Get-Date) -Encoding UTF8
}

# ---------- 4. モデル ----------
Step 4 "MiniMax H3 Image モデルのダウンロード（Hugging Face）"
Run $Py @("-s", "-m", "pip", "install", "--no-warn-script-location", "-U", "huggingface_hub[hf_xet]")
$files = Get-ModelFiles
$models = Join-Path $Comfy "models"
foreach ($f in $files) {
    Say "ダウンロード: $f"
    $code = "import warnings; warnings.filterwarnings('ignore'); from huggingface_hub.utils import logging as l; l.set_verbosity_error(); from huggingface_hub import hf_hub_download; hf_hub_download('$Repo', '$f', local_dir=r'$models')"
    Run $Py @("-s", "-c", $code)
}

# ---------- 5. ワークフロー ----------
Step 5 "ワークフローの配置"
Apply-EasyH3Files

Set-Content $Marker ("v{0} / installed {1} / GPU {2} / DiT {3} / TE {4}" -f $VERSION, (Get-Date), $gpuName, $DIT_TYPE, $TEXT_ENCODER) -Encoding UTF8
Remove-Item (Join-Path $dl "7zr.exe") -ErrorAction SilentlyContinue
Write-Host ""
Say "インストール完了！" "Green"
Start-Comfy
