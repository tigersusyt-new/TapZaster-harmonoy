@echo off
set NODE_HOME=C:\Users\user\AppData\Local\Huawei\DevEco Studio\tools\node
set JAVA_HOME=C:\Users\user\AppData\Local\Huawei\DevEco Studio\jbr
set DEVECO_SDK_HOME=C:\Users\user\AppData\Local\Huawei\DevEco Studio\sdk
set PATH=%NODE_HOME%;%JAVA_HOME%\bin;%PATH%
"%NODE_HOME%\node.exe" "C:\Users\user\AppData\Local\Huawei\DevEco Studio\tools\hvigor\bin\hvigorw.js" --mode module -p product=default assembleHap --no-daemon