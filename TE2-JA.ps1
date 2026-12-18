param(
 [Parameter(Mandatory=$true)][ValidateSet('Apply','Restore')][string]$Action,
 [string]$GameDir,
 [string]$PatchZip,
 [switch]$NoPrompt
)
$ErrorActionPreference='Stop'
$Original='B28F9D5C8BED671236A0BAE751C5188A2FB9389408F62D82E391B4E3D16F7354'
$Patched='AB40E7EC8E7CA56D10FA8F46121E883315BF32769202ABD54297816BC201E022'
$Archive='188C488AF2EC133EDB4BC9462BEA92A32C1C8C19418104212DA7E49AB36B5AE4'
$MapHash='5BD7FA51749A1B56DBDC28FC0E46296FCAF89FBC651850075291D8E0E568B162'
function Sha([string]$Path){ (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash }
function Check-Closed {
 if(Get-Process -Name 'TheEscapists2' -ErrorAction SilentlyContinue){throw 'Close The Escapists 2, then try again.'}
}
function Confirm-Action([string]$Prompt){
 if(-not $NoPrompt -and (Read-Host "$Prompt [y/N]") -notmatch '^(y|yes)$'){throw 'Cancelled. Nothing changed.'}
}
function Find-Game {
 $steam = (Get-ItemProperty -LiteralPath 'HKCU:\Software\Valve\Steam' -Name SteamPath -ErrorAction SilentlyContinue).SteamPath
 if(!$steam){return}
 $libs=@($steam)
 $cfg=Join-Path $steam 'steamapps\libraryfolders.vdf'
 if(Test-Path -LiteralPath $cfg -PathType Leaf){
   $libs+=@([regex]::Matches((Get-Content -LiteralPath $cfg -Raw),'"path"\s*"([^"]+)"') | ForEach-Object { $_.Groups[1].Value.Replace('\\','\') })
 }
 $libs | ForEach-Object { Join-Path $_ 'steamapps\common\The Escapists 2' } | Select-Object -Unique | Where-Object {Test-Path -LiteralPath (Join-Path $_ 'TheEscapists2.exe') -PathType Leaf}
}
function Read-OldAsset([string]$Zip){
 Add-Type -AssemblyName System.IO.Compression.FileSystem
 $z=[IO.Compression.ZipFile]::OpenRead($Zip)
 try{
  $entry=$z.GetEntry('Resourse_Win/resources.assets')
  if(!$entry -or $entry.Length -ne 107195824){throw 'Wrong archive entry.'}
  $entryStream=$entry.Open()
  try{
    $bytes=[byte[]]::new([int]$entry.Length);$offset=0
    while($offset -lt $bytes.Length){
      $k=$entryStream.Read($bytes,$offset,$bytes.Length-$offset)
      if($k -le 0){throw 'Truncated archive.'}
      $offset+=$k
    }
    return ,$bytes
  }finally{$entryStream.Dispose()}
 }finally{$z.Dispose()}
}
function Write-Candidate([string]$Live,[string]$Zip,[string]$Temp){
 $map=Join-Path $PSScriptRoot 'copy-map.bin.gz'
 if((Sha $map) -ne $MapHash){throw 'Broken patch map.'}
 $base=[IO.File]::ReadAllBytes($Live)
 if($base.Length -ne 102918068 -or (Sha $Live) -ne $Original){throw 'Original file changed.'}
 $old=Read-OldAsset $Zip
 $file=[IO.File]::OpenRead($map)
 $zipStream=[IO.Compression.GZipStream]::new($file,[IO.Compression.CompressionMode]::Decompress)
 $reader=[IO.BinaryReader]::new($zipStream)
 $out=[IO.File]::Open($Temp,[IO.FileMode]::CreateNew,[IO.FileAccess]::Write,[IO.FileShare]::None)
 try{
   if([Text.Encoding]::ASCII.GetString($reader.ReadBytes(5)) -ne 'TE2J1'){throw 'Invalid patch map.'}
   $total=$reader.ReadUInt32()
   $count=$reader.ReadUInt32()
   if($total -ne 103012024 -or $count -ne 84259){throw 'Unexpected patch map length.'}
   for($i=0;$i -lt $count;$i++){
     $which=$reader.ReadByte();$at=$reader.ReadUInt32();$len=$reader.ReadUInt32()
     if($which -eq 0){$src=$base}elseif($which -eq 1){$src=$old}else{throw 'Invalid source.'}
     if($len -le 0 -or ([long]$at+$len) -gt $src.Length -or ($out.Position+$len) -gt $total){throw 'Invalid copy span.'}
     $out.Write($src,[int]$at,[int]$len)
   }
   if($out.Position -ne $total -or $zipStream.ReadByte() -ne -1){throw 'Incomplete result.'}
 }finally{$out.Dispose();$reader.Dispose();$file.Dispose()}
 if((Sha $Temp) -ne $Patched){throw 'Patched file checksum failed. Nothing installed.'}
}
try{
 if(!$GameDir){
   $found=@(Find-Game)
   if($found.Count -eq 1){$GameDir=$found[0]}
   else{
     Write-Host 'Steam Library > The Escapists 2 > Manage > Browse local files'
     $GameDir=(Read-Host 'Paste the game folder').Trim().Trim('"')
   }
 }
 $game=(Get-Item -LiteralPath $GameDir).FullName
 if(!(Test-Path -LiteralPath (Join-Path $game 'TheEscapists2.exe') -PathType Leaf)){throw 'Not the game folder.'}
 $common=Split-Path -Parent $game
 $manifest=Join-Path (Split-Path -Parent $common) 'appmanifest_641990.acf'
 if((Get-Content -LiteralPath $manifest -Raw) -notmatch '(?m)^\s*"buildid"\s+"27474932"'){throw 'Unsupported Steam build. Requires 27474932.'}
 $data=Join-Path $game 'TheEscapists2_Data'
 $live=Join-Path $data 'resources.assets'
 $bak=Join-Path $data 'resources.assets.te2ja-backup'
 foreach($p in @($data,$live,$bak)){
  if((Test-Path -LiteralPath $p) -and ((Get-Item -LiteralPath $p).Attributes -band [IO.FileAttributes]::ReparsePoint)){throw 'Linked game paths are not supported.'}
 }
 Check-Closed
 $actual=Sha $live
 if((Test-Path -LiteralPath $bak) -and (Sha $bak) -ne $Original){throw 'Backup does not match the original.'}
 if($Action -eq 'Apply' -and $actual -eq $Patched){Write-Host 'Japanese patch already installed.';exit 0}
 if($Action -eq 'Restore' -and $actual -eq $Original){Write-Host 'Already original.';exit 0}
 if($Action -eq 'Apply'){
  if($actual -ne $Original){throw 'Unexpected original. Verify integrity in Steam before trying again.'}
  if(!$PatchZip){
   $PatchZip=@((Join-Path $PSScriptRoot 'Resourse_Win.zip'),(Join-Path $env:USERPROFILE 'Downloads\Resourse_Win.zip')) | Where-Object {Test-Path -LiteralPath $_ -PathType Leaf} | Select-Object -First 1
   if(!$PatchZip){$PatchZip=(Read-Host 'Paste the path to Resourse_Win.zip').Trim().Trim('"')}
  }
  if((Sha $PatchZip) -ne $Archive){throw 'Wrong ZIP. Get Resourse_Win.zip from the original release.'}
  Confirm-Action 'Apply Japanese and back up the original?'
  $expected=$Patched
 }else{
  if($actual -ne $Patched -or !(Test-Path -LiteralPath $bak -PathType Leaf)){throw 'Unknown installed file or missing backup. Use Steam file verification.'}
  Confirm-Action 'Restore the Steam original?'
  $expected=$Original
 }
 $tmp=Join-Path $data ('.te2ja-stage-'+[guid]::NewGuid().ToString('N'))
 $previous=Join-Path $data ('.te2ja-previous-'+[guid]::NewGuid().ToString('N'))
 try{
  if($Action -eq 'Apply'){Write-Candidate $live $PatchZip $tmp}
  else{[IO.File]::Copy($bak,$tmp,$false)}
  Check-Closed
  if((Sha $tmp) -ne $expected -or (Sha $live) -ne $actual){throw 'File changed during preparation.'}
  if($Action -eq 'Apply' -and !(Test-Path -LiteralPath $bak)){[IO.File]::Copy($live,$bak,$false)}
  if((Sha $bak) -ne $Original){throw 'Backup verification failed.'}
  [IO.File]::Replace($tmp,$live,$previous)
  if((Sha $live) -ne $expected){throw "Verification failed. Previous file: $previous"}
  Remove-Item -LiteralPath $previous
 }finally{
  if(Test-Path -LiteralPath $tmp){Remove-Item -LiteralPath $tmp}
 }
 if($Action -eq 'Apply'){Write-Host 'Installed. Start from Steam. Use the English language option if needed.'}
 else{Write-Host 'Restored. Original backup kept.'}
}catch{
 Write-Host ('Stopped: '+$_.Exception.Message) -ForegroundColor Red
 exit 1
}
