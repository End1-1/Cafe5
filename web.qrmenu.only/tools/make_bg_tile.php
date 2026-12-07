<?php
$src = dirname(__DIR__) . '/frontend/src/assets/bg-slate-src.png';
$out = dirname(__DIR__) . '/frontend/src/assets/bg-slate.jpg';
if (!is_file($src)) {
    // fallback copy from cursor assets if present
    $alt = 'C:/Users/vasili/.cursor/projects/c-Development-projects-cafe5/assets/bg-a859756f-4686-4e2e-99f8-0a82ee59b79c.png';
    if (is_file($alt)) {
        @mkdir(dirname($src), 0775, true);
        copy($alt, $src);
    }
}
$im = @imagecreatefrompng($src);
if (!$im) {
    fwrite(STDERR, "cannot read png\n");
    exit(1);
}
$w = imagesx($im);
$h = imagesy($im);
$cw = min(512, (int)($w * 0.35));
$ch = min(512, (int)($h * 0.25));
$sx = max(0, (int)($w * 0.55));
$sy = max(0, (int)($h * 0.05));
$tile = imagecreatetruecolor($cw * 2, $ch * 2);
imagecopy($tile, $im, 0, 0, $sx, $sy, $cw, $ch);
for ($x = 0; $x < $cw; $x++) {
    for ($y = 0; $y < $ch; $y++) {
        $c = imagecolorat($tile, $x, $y);
        imagesetpixel($tile, $cw * 2 - 1 - $x, $y, $c);
    }
}
for ($x = 0; $x < $cw * 2; $x++) {
    for ($y = 0; $y < $ch; $y++) {
        $c = imagecolorat($tile, $x, $y);
        imagesetpixel($tile, $x, $ch * 2 - 1 - $y, $c);
    }
}
imagejpeg($tile, $out, 82);
imagedestroy($im);
imagedestroy($tile);
echo "tile ok " . filesize($out) . "\n";
