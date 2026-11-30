<#
.SYNOPSIS
    SOP 第3步补充：随机判定脚本（开头结尾组合 + 名言位置）。

.DESCRIPTION
    两次独立随机，规则对应《公众号写作SOP.md》第3步补充：

      1. 开头结尾组合：随机生成一个 1~4 的整数
         1 = 有开头 / 有结尾
         2 = 无开头 / 无结尾
         3 = 有开头 / 无结尾
         4 = 无开头 / 有结尾

      2. 名言位置：随机生成一个 1~2 的整数
         1 = E1 前半部分
         2 = E2 后半部分

    随机源使用 .NET 加密级随机数生成器 System.Security.Cryptography.RandomNumberGenerator：
      - 不传种子，每次结果不可复现；
      - 脚本不读取账号、主题、历史记录等任何外部条件，不做加权、不排除任何组合；
      - 两次抽取相互独立。

.PARAMETER Times
    抽取次数，默认 1。

.PARAMETER Seed
    可选调试种子；仅用于复现同一组结果。正式写作流程不要传。

.EXAMPLE
    pwsh scripts/random_judge.ps1
    pwsh scripts/random_judge.ps1 -Times 10
    pwsh scripts/random_judge.ps1 -Seed 42
#>

param(
    [int]$Times = 1,
    [int]$Seed
)

# 开头结尾组合映射：随机数 -> 开头 / 结尾
$comboMap = @{
    1 = @{ Open = '有开头'; Close = '有结尾' }
    2 = @{ Open = '无开头'; Close = '无结尾' }
    3 = @{ Open = '有开头'; Close = '无结尾' }
    4 = @{ Open = '无开头'; Close = '有结尾' }
}

# 名言位置映射：随机数 -> 位置
$quoteMap = @{
    1 = 'E1 前半部分'
    2 = 'E2 后半部分'
}

# 正式流程不传 Seed：走加密级随机源；传 Seed 仅用于调试复现
if ($PSBoundParameters.ContainsKey('Seed')) {
    $rng = [System.Random]::new($Seed)
    $nextCombo = { $rng.Next(1, 5) }   # 1~4
    $nextQuote = { $rng.Next(1, 3) }   # 1~2
}
else {
    $nextCombo = { [System.Security.Cryptography.RandomNumberGenerator]::GetInt32(1, 5) }  # 1~4
    $nextQuote = { [System.Security.Cryptography.RandomNumberGenerator]::GetInt32(1, 3) }  # 1~2
}

$results = for ($i = 1; $i -le $Times; $i++) {
    $combo = & $nextCombo
    $quote = & $nextQuote

    [PSCustomObject]@{
        次数       = $i
        组合随机数 = $combo
        开头       = $comboMap[$combo].Open
        结尾       = $comboMap[$combo].Close
        名言随机数 = $quote
        名言位置   = $quoteMap[$quote]
    }
}

$results | Format-Table -AutoSize
