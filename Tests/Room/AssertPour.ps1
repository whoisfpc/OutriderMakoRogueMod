param([string[]]$Events)
# Compare only the relevant events, preserving their actual order and count.
$actual=foreach ($line in $Events) {
    $fields=$line.Split('|')
    switch ($fields[3]) {
        'PRESS'  {$fields[4]}
        'NECTAR' {"N$($fields[4])"}
        'STATE'  {if ($fields[5] -in 'Dash','Cling','AttackPourSyrup','AttackTenchu'){$fields[5]}}
    }
}
$manual='N10 A A Dash Cling Y AttackPourSyrup Cling N9'
$quick='N9 A Y Dash Cling AttackPourSyrup Cling N8 X AttackTenchu'
if (($actual -join ' ') -cne "$manual $quick"){
    throw "Unexpected manual / quick pour sequence: $actual"
}
