param(
    [Parameter(Mandatory = $true)]
    [string]$Path
)

if (-not (Test-Path $Path)) {
    Write-Error "File not found: $Path"
    exit 1
}

$quiz = Get-Content -Raw -Encoding UTF8 -Path $Path | ConvertFrom-Json
$errors = New-Object System.Collections.Generic.List[string]
$warnings = New-Object System.Collections.Generic.List[string]

$validQuestionTypes = @("Buttons", "Checkboxes", "Reorder", "Type answer", "Range", "Pinpoint", "Info slide")
$boostTypes = @("Location", "Street View")
$questionTimers = @(5, 10, 20, 45, 80)
$infoTimers = @(1, 3, 6, 12, 30)

# Metadata checks
if ([string]::IsNullOrWhiteSpace($quiz.title)) {
    $errors.Add("Missing quiz 'title'.")
} elseif ($quiz.title.Length -gt 75) {
    $errors.Add("Quiz 'title' exceeds 75 chars ($($quiz.title.Length)): $($quiz.title)")
}

if ($quiz.description -and $quiz.description.Length -gt 250) {
    $errors.Add("Quiz 'description' exceeds 250 chars ($($quiz.description.Length)).")
}

if (-not $quiz.slides -or $quiz.slides.Count -eq 0) {
    $errors.Add("Quiz has no 'slides'.")
}

$totalTimerSec = 0
$slideIndex = 0
foreach ($s in $quiz.slides) {
    $slideIndex++
    $prefix = "Slide #$slideIndex ($($s.type))"

    if ($boostTypes -contains $s.type) {
        $errors.Add("$prefix uses Boost-gated type '$($s.type)'. Replace with 'Pinpoint' + image.")
        continue
    }
    if ($validQuestionTypes -notcontains $s.type) {
        $errors.Add("$prefix has unknown type '$($s.type)'.")
        continue
    }

    $t = [int]$s.time_sec
    $totalTimerSec += $t

    if ($s.type -eq "Info slide") {
        if ([string]::IsNullOrWhiteSpace($s.text)) {
            $errors.Add("$prefix missing 'text'.")
        } elseif ($s.text.Length -gt 250) {
            $errors.Add("$prefix 'text' exceeds 250 chars ($($s.text.Length)).")
        }
        if ($infoTimers -notcontains $t) {
            $warnings.Add("$prefix timer ${t}s is not a standard Info slide preset ($($infoTimers -join ', ')).")
        }
        if ($quiz.language -eq "vi" -and $s.question_voice -and $s.question_voice -notin @("Vietnamese (Linh)", "No voice")) {
            $warnings.Add("$prefix question_voice is '$($s.question_voice)' instead of 'Vietnamese (Linh)'.")
        }
    } else {
        if ([string]::IsNullOrWhiteSpace($s.question)) {
            $errors.Add("$prefix missing 'question'.")
        } else {
            if ($s.question.Length -gt 120) {
                $errors.Add("$prefix 'question' exceeds 120 chars ($($s.question.Length)): $($s.question)")
            } elseif ($s.question.Length -gt 85 -and $s.question_voice -eq "Vietnamese (Linh)") {
                $warnings.Add("$prefix 'question' is $($s.question.Length) chars (>85); typewriter animation may lag behind Vietnamese (Linh) TTS.")
            }
        }

        if ($questionTimers -notcontains $t) {
            $warnings.Add("$prefix timer ${t}s is not a standard question preset ($($questionTimers -join ', ')).")
        }

        if ($quiz.language -eq "vi") {
            if ($s.question_voice -ne "Vietnamese (Linh)") {
                $warnings.Add("$prefix question_voice is '$($s.question_voice)' (expected 'Vietnamese (Linh)').")
            }
            if ($s.answer_voice -ne "Vietnamese (Linh)") {
                $warnings.Add("$prefix answer_voice is '$($s.answer_voice)' (expected 'Vietnamese (Linh)').")
            }
        }

        if ($s.type -in @("Buttons", "Checkboxes", "Reorder")) {
            if (-not $s.options -or $s.options.Count -lt 2) {
                $errors.Add("$prefix requires at least 2 options.")
            } else {
                foreach ($opt in $s.options) {
                    $label = if ($opt -is [string]) { $opt } else { $opt.text }
                    if ($label.Length -gt 75) {
                        $errors.Add("$prefix option exceeds 75 chars ($($label.Length)): $label")
                    }
                }
            }
        } elseif ($s.type -eq "Type answer") {
            if (-not $s.accepted_answers -or $s.accepted_answers.Count -eq 0) {
                $errors.Add("$prefix requires 'accepted_answers'.")
            } else {
                if ($s.accepted_answers.Count -lt 2) {
                    $warnings.Add("$prefix has only 1 accepted answer; consider adding lowercase/unaccented/alias variants.")
                }
                foreach ($ans in $s.accepted_answers) {
                    if ($ans.Length -gt 75) {
                        $errors.Add("$prefix accepted answer exceeds 75 chars ($($ans.Length)): $ans")
                    }
                }
            }
        } elseif ($s.type -eq "Range") {
            if ($null -eq $s.min -or $null -eq $s.max -or $null -eq $s.correct) {
                $errors.Add("$prefix Range requires 'min', 'max', and 'correct'.")
            } elseif ([double]$s.correct -lt [double]$s.min -or [double]$s.correct -gt [double]$s.max) {
                $errors.Add("$prefix Range 'correct' ($($s.correct)) is outside [$($s.min), $($s.max)].")
            }
        }
    }

    if ($s.media -and $s.media.type -eq "youtube" -and $s.media.duration_sec) {
        if ([int]$s.media.duration_sec -gt $t) {
            $errors.Add("$prefix YouTube clip duration ($($s.media.duration_sec)s) exceeds slide timer (${t}s).")
        }
    }
}

$estTransitionsMin = [math]::Round(($quiz.slides.Count * 16) / 60.0, 1)
$estActiveMin = [math]::Round($totalTimerSec / 60.0, 1)
$estTotalMin = [math]::Round($estActiveMin + $estTransitionsMin, 1)

Write-Output "=== Quiz.com Blueprint Validation ==="
Write-Output "Title      : $($quiz.title)"
Write-Output "Language   : $($quiz.language)"
Write-Output "Slides     : $($quiz.slides.Count)"
Write-Output "ActiveTime : $estActiveMin min (${totalTimerSec}s)"
Write-Output "EstSession : ~$estTotalMin min (including transitions/voice/host pace)"
Write-Output "Errors     : $($errors.Count)"
Write-Output "Warnings   : $($warnings.Count)"

if ($warnings.Count -gt 0) {
    Write-Output "`n[WARNINGS]"
    $warnings | ForEach-Object { Write-Output "  - $_" }
}
if ($errors.Count -gt 0) {
    Write-Output "`n[ERRORS]"
    $errors | ForEach-Object { Write-Output "  - $_" }
    exit 1
}
Write-Output "`nVALIDATION PASSED"
exit 0
