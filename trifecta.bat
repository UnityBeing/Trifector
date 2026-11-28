@echo off
title Trifecta - Do not close
:loop
:: Dynamic WARP route (finds TUN index each cycle)
for /f "tokens=2" %%i in ('route print 0.0.0.0 ^| findstr "192.0.2.1"') do set WARP_IF=%%i
route add 0.0.0.0 mask 0.0.0.0 192.0.2.1 if %WARP_IF% metric 5 -p 2>nul
:: SSH SOCKS5 loop
ssh -D 1080 -N -C ssh.YOURDOMAIN.xyz
timeout /t 5
goto loop   
