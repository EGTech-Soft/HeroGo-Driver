$file = "d:\test\tayer_delivery\lib\features\order\screens\order_details_screen.dart"
$content = Get-Content $file -Raw -Encoding UTF8

# ── Delivery-stage calls: add isPickupStage: false ───────────────────────────

# Call 1: pickedUp + parcel + chargePayer != sender (OTP screen)
$content = $content -replace (
  '(cod: true,\r\n\s+isParcel: parcel,\r\n\s+\),\r\n\s+isScrollControlled: true,\r\n\s+\)\.then\(\(value\) \{)'),
  ('cod: true,' + "`r`n" + '                                                         isParcel: parcel,' + "`r`n" +
   '                                                         isPickupStage: false,' + "`r`n" +
   '                                                       ),' + "`r`n" +
   '                                                       isScrollControlled: true,' + "`r`n" +
   '                                                     ).then((value) {')

# Call 2: show_price_view after above OTP (isSenderPay: false, delivery)
$content = $content -replace (
  '(isSenderPay: false,\r\n\s+isParcel: parcel,\r\n\s+\),\r\n\s+isScrollControlled:\r\n\s+true,\r\n\s+\);\r\n\s+\}\r\n\s+\}\);\r\n\s+\} else if \(\(Get)'),
  ('isSenderPay: false,' + "`r`n" +
   '                                                             isParcel: parcel,' + "`r`n" +
   '                                                             isPickupStage: false,' + "`r`n" +
   '                                                           ),' + "`r`n" +
   '                                                           isScrollControlled:' + "`r`n" +
   '                                                               true,' + "`r`n" +
   '                                                         );' + "`r`n" +
   '                                                       }' + "`r`n" +
   '                                                     });' + "`r`n" +
   '                                                   } else if ((Get')

Write-Host "Replacements done, writing file..."
Set-Content $file -Value $content -Encoding UTF8 -NoNewline
Write-Host "Done."
