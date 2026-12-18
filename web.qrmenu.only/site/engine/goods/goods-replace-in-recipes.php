<?php
#(C) 2024-2026 Kudryashov Vasili
require_once __DIR__ . "/goods.php";

$goods = new Goods();
$goods->replaceInRecipes();
