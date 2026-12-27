param($data,$Room,[bool]$Smoke)
$order=0
$target='-1'
if($Room -and !($Smoke -and $Room -eq 'rm_title')){
    $orders=@{rekishi=2;iwato=5;korou=6;yama=9;yamino=11;kaede=14;haka=17;numa=20;miya=21}
    $level=$data.Rooms | Where-Object {$_.Name.Content -ceq $Room}
    if (!$level -or $Room -cnotmatch '^rm_([a-z]+)([0-9]{2}|_boss)$' -or !$orders.ContainsKey($Matches[1]) -or $level.GameObjects.ObjectDefinition.Name.Content -notcontains 'oDev_start_loc'){throw "Unsupported room: $Room"}
    $order=$orders[$Matches[1]]
    $target=$Room
}
return $target,$order
