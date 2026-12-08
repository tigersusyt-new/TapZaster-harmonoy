# Only i and god knows how this make it compile
# sence i frogot how it works only god knows how it works

# --- CONFIGURATION ---
SDK_ROOT = C:/android_sdk
PLATFORM_JAR = $(SDK_ROOT)/platforms/android-21/android.jar
BUILD_TOOLS = $(SDK_ROOT)/build-tools/21.1.2

# Tools 
# JAVAC used to be hardcoded to use the local path of the java 8 install i once had
JAVAPATH = C:/Users/vukiYT2011/AppData/Local/Programs/Eclipse Adoptium/jdk-8.0.482.8-hotspot/bin
JAVAC = "$(JAVAPATH)/javac"
DX = $(BUILD_TOOLS)/dx.bat
AAPT = $(BUILD_TOOLS)/aapt.exe
APKSIGNER = $(BUILD_TOOLS)/apksigner.bat

# Project Paths
GEN_DIR = gen
OBJ_DIR = obj
BIN_DIR = bin
LIBS_DIR = libs

# Library JARs
CLASSPATH = "obj"


# --- BUILD TARGETS ---

all: clean setup build_res compile_java dex_and_package sign alignnew

setup:
	mkdir -p $(GEN_DIR) $(OBJ_DIR) $(BIN_DIR)

clean:
	rm -rf $(GEN_DIR) $(OBJ_DIR) $(BIN_DIR)
superclean:
	rm -rf $(GEN_DIR) $(OBJ_DIR) $(BIN_DIR)
	rm app.apk java_files.txt
build_res:
	$(AAPT) package -f -m \
		-J $(GEN_DIR) \
		-M AndroidManifest.xml \
		-S res \
		-I $(PLATFORM_JAR) \
		-F $(BIN_DIR)/resources.apk		
build_resnew:
	$(AAPT) package -f -m \
		-J $(GEN_DIR) \
		-M newandroid/AndroidManifest.xml \
		-S res \
		-I $(PLATFORM_JAR) \
		-F $(BIN_DIR)/resources.apk

compile_java:
	/usr/bin/find src -name "*.java" > java_files.txt
	# replace with 1.8 if you are using an newer version of jdk	
	$(JAVAC) -source 1.7 -target 1.7 -Xmaxerrs 1000 \
		-bootclasspath $(PLATFORM_JAR) \
		-d obj \
		-cp $(CLASSPATH) \
		gen/com/vukidev/tapzaster/R.java \
		@java_files.txt \
		-Xlint:-options
#cmd.exe /c "$(DX) --dex --output=bin\\classes.dex obj\\ $(LIBS_DIR)\\*.jar"
#cp $(BIN_DIR)/resources.apk $(BIN_DIR)/app-unsigned.apk
dex_and_package:
	$(AAPT) package -f -M AndroidManifest.xml -S res -A assets -I $(PLATFORM_JAR) -F bin\app-unsigned.apk
	"$(JAVAPATH)/java" -Xmx1024M -Xss1m -jar $(BUILD_TOOLS)/lib/dx.jar --dex --output=$(BIN_DIR)/classes.dex $(OBJ_DIR)
	"$(JAVAPATH)/jar" -uf $(BIN_DIR)/app-unsigned.apk -C $(BIN_DIR) classes.dex
	
sign:
	# if u get an error here type "make generatekey"
	"$(JAVAPATH)/jarsigner" -verbose -sigalg SHA1withRSA -digestalg SHA1 -keystore k.keystore -storepass android -keypass android $(BIN_DIR)/app-unsigned.apk nameofalias
	cp "bin/app-unsigned.apk" "bin/app-signed.apk"
	
alignnew:
	$(BUILD_TOOLS)/zipalign.exe -f 4 bin/app-signed.apk app.apk	
	#FINISHED

generatekey:
	keytool -genkey -v -keystore k.keystore -alias nameofalias -keyalg RSA -keysize 2048 -validity 10000 -storepass android -keypass android -dname "CN=VukiDev,O=VukiDev,C=US"
