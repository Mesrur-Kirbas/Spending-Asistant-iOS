#!/usr/bin/env python3
"""Generate SpendingAssistant.xcodeproj from Swift sources."""
import uuid
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
APP_DIR = ROOT / "SpendingAssistant"
PROJECT = "SpendingAssistant"


def u():
    return uuid.uuid4().hex[:24].upper()


swift_files = sorted(APP_DIR.rglob("*.swift"))

ids = {k: u() for k in [
    "project", "target", "product", "main_group", "products_group", "app_group",
    "sources_phase", "resources_phase", "frameworks_phase",
    "config_target", "config_project", "debug_t", "release_t", "debug_p", "release_p",
    "assets_ref", "assets_bf", "plist_ref",
]}
for i, sf in enumerate(swift_files):
    ids[f"ref_{i}"] = u()
    ids[f"bf_{i}"] = u()

TARGET_DEBUG_SETTINGS = """
				ASSETCATALOG_COMPILER_GLOBAL_ACCENT_COLOR_NAME = AccentColor;
				CODE_SIGN_STYLE = Automatic;
				CURRENT_PROJECT_VERSION = 1;
				ENABLE_PREVIEWS = YES;
				GENERATE_INFOPLIST_FILE = NO;
				INFOPLIST_FILE = SpendingAssistant/Info.plist;
				INFOPLIST_KEY_CFBundleDisplayName = "Harcama Asistanı";
				INFOPLIST_KEY_NSCameraUsageDescription = "Fiş fotoğrafı çekmek için kamera erişimi.";
				INFOPLIST_KEY_NSPhotoLibraryUsageDescription = "Fiş fotoğrafı seçmek için galeri erişimi.";
				INFOPLIST_KEY_UIApplicationSceneManifest_Generation = YES;
				INFOPLIST_KEY_UILaunchScreen_Generation = YES;
				INFOPLIST_KEY_UISupportedInterfaceOrientations = UIInterfaceOrientationPortrait;
				LD_RUNPATH_SEARCH_PATHS = (
					"$(inherited)",
					"@executable_path/Frameworks",
				);
				MARKETING_VERSION = 1.0;
				PRODUCT_BUNDLE_IDENTIFIER = com.spendingassistant.app;
				PRODUCT_NAME = "$(TARGET_NAME)";
				SWIFT_EMIT_LOC_STRINGS = YES;
				SWIFT_VERSION = 5.0;
				TARGETED_DEVICE_FAMILY = "1,2";
"""

PROJECT_DEBUG_SETTINGS = """
				ALWAYS_SEARCH_USER_PATHS = NO;
				CLANG_ENABLE_MODULES = YES;
				CLANG_CXX_LANGUAGE_STANDARD = "gnu++20";
				CLANG_CXX_LIBRARY = "libc++";
				COPY_PHASE_STRIP = NO;
				DEBUG_INFORMATION_FORMAT = dwarf;
				ENABLE_STRICT_OBJC_MSGSEND = YES;
				ENABLE_TESTABILITY = YES;
				GCC_C_LANGUAGE_STANDARD = gnu17;
				GCC_DYNAMIC_NO_PIC = NO;
				GCC_NO_COMMON_BLOCKS = YES;
				GCC_OPTIMIZATION_LEVEL = 0;
				GCC_PREPROCESSOR_DEFINITIONS = (
					"DEBUG=1",
					"$(inherited)",
				);
				GCC_WARN_64_TO_32_BIT_CONVERSION = YES;
				GCC_WARN_ABOUT_RETURN_TYPE = YES_ERROR;
				GCC_WARN_UNDECLARED_SELECTOR = YES;
				GCC_WARN_UNINITIALIZED_AUTOS = YES_AGGRESSIVE;
				GCC_WARN_UNUSED_FUNCTION = YES;
				GCC_WARN_UNUSED_VARIABLE = YES;
				IPHONEOS_DEPLOYMENT_TARGET = 17.0;
				MTL_ENABLE_DEBUG_INFO = INCLUDE_SOURCE;
				ONLY_ACTIVE_ARCH = YES;
				SDKROOT = iphoneos;
				SWIFT_ACTIVE_COMPILATION_CONDITIONS = "DEBUG $(inherited)";
				SWIFT_OPTIMIZATION_LEVEL = "-Onone";
"""

PROJECT_RELEASE_SETTINGS = """
				ALWAYS_SEARCH_USER_PATHS = NO;
				CLANG_ENABLE_MODULES = YES;
				CLANG_CXX_LANGUAGE_STANDARD = "gnu++20";
				CLANG_CXX_LIBRARY = "libc++";
				COPY_PHASE_STRIP = NO;
				DEBUG_INFORMATION_FORMAT = "dwarf-with-dsym";
				ENABLE_NS_ASSERTIONS = NO;
				ENABLE_STRICT_OBJC_MSGSEND = YES;
				GCC_C_LANGUAGE_STANDARD = gnu17;
				GCC_NO_COMMON_BLOCKS = YES;
				GCC_WARN_64_TO_32_BIT_CONVERSION = YES;
				GCC_WARN_ABOUT_RETURN_TYPE = YES_ERROR;
				GCC_WARN_UNDECLARED_SELECTOR = YES;
				GCC_WARN_UNINITIALIZED_AUTOS = YES_AGGRESSIVE;
				GCC_WARN_UNUSED_FUNCTION = YES;
				GCC_WARN_UNUSED_VARIABLE = YES;
				IPHONEOS_DEPLOYMENT_TARGET = 17.0;
				MTL_ENABLE_DEBUG_INFO = NO;
				SDKROOT = iphoneos;
				SWIFT_COMPILATION_MODE = wholemodule;
				VALIDATE_PRODUCT = YES;
"""

lines = []
lines.append("// !$*UTF8*$!")
lines.append("{")
lines.append("\tarchiveVersion = 1;")
lines.append("\tclasses = {};")
lines.append("\tobjectVersion = 56;")
lines.append("\tobjects = {")

lines.append("\n/* Begin PBXBuildFile section */")
for i, sf in enumerate(swift_files):
    lines.append(
        f"\t\t{ids[f'bf_{i}']} /* {sf.name} in Sources */ = {{isa = PBXBuildFile; fileRef = {ids[f'ref_{i}']} /* {sf.name} */; }};"
    )
lines.append(
    f"\t\t{ids['assets_bf']} /* Assets.xcassets in Resources */ = {{isa = PBXBuildFile; fileRef = {ids['assets_ref']} /* Assets.xcassets */; }};"
)
lines.append("/* End PBXBuildFile section */")

lines.append("\n/* Begin PBXFileReference section */")
lines.append(
    f"\t\t{ids['product']} /* {PROJECT}.app */ = {{isa = PBXFileReference; explicitFileType = wrapper.application; includeInIndex = 0; path = {PROJECT}.app; sourceTree = BUILT_PRODUCTS_DIR; }};"
)
for i, sf in enumerate(swift_files):
    rel = sf.relative_to(APP_DIR)
    lines.append(
        f"\t\t{ids[f'ref_{i}']} /* {sf.name} */ = {{isa = PBXFileReference; lastKnownFileType = sourcecode.swift; path = \"{rel}\"; sourceTree = \"<group>\"; }};"
    )
lines.append(
    f"\t\t{ids['assets_ref']} /* Assets.xcassets */ = {{isa = PBXFileReference; lastKnownFileType = folder.assetcatalog; path = Assets.xcassets; sourceTree = \"<group>\"; }};"
)
lines.append(
    f"\t\t{ids['plist_ref']} /* Info.plist */ = {{isa = PBXFileReference; lastKnownFileType = text.plist.xml; path = Info.plist; sourceTree = \"<group>\"; }};"
)
lines.append("/* End PBXFileReference section */")

lines.append("\n/* Begin PBXFrameworksBuildPhase section */")
lines.append(f"\t\t{ids['frameworks_phase']} /* Frameworks */ = {{")
lines.append("\t\t\tisa = PBXFrameworksBuildPhase;")
lines.append("\t\t\tbuildActionMask = 2147483647;")
lines.append("\t\t\tfiles = ();")
lines.append("\t\t\trunOnlyForDeploymentPostprocessing = 0;")
lines.append("\t\t};")
lines.append("/* End PBXFrameworksBuildPhase section */")

lines.append("\n/* Begin PBXGroup section */")
lines.append(f"\t\t{ids['products_group']} /* Products */ = {{")
lines.append("\t\t\tisa = PBXGroup;")
lines.append(f"\t\t\tchildren = ({ids['product']} /* {PROJECT}.app */,);")
lines.append("\t\t\tname = Products;")
lines.append("\t\t\tsourceTree = \"<group>\";")
lines.append("\t\t};")

children = [f"{ids[f'ref_{i}']} /* {swift_files[i].name} */," for i in range(len(swift_files))]
children += [
    f"{ids['assets_ref']} /* Assets.xcassets */,",
    f"{ids['plist_ref']} /* Info.plist */,",
]
lines.append(f"\t\t{ids['app_group']} /* SpendingAssistant */ = {{")
lines.append("\t\t\tisa = PBXGroup;")
lines.append("\t\t\tchildren = (")
for c in children:
    lines.append(f"\t\t\t\t{c}")
lines.append("\t\t\t);")
lines.append("\t\t\tpath = SpendingAssistant;")
lines.append("\t\t\tsourceTree = \"<group>\";")
lines.append("\t\t};")

lines.append(f"\t\t{ids['main_group']} = {{")
lines.append("\t\t\tisa = PBXGroup;")
lines.append(
    f"\t\t\tchildren = ({ids['app_group']} /* SpendingAssistant */, {ids['products_group']} /* Products */,);"
)
lines.append("\t\t\tsourceTree = \"<group>\";")
lines.append("\t\t};")
lines.append("/* End PBXGroup section */")

lines.append("\n/* Begin PBXNativeTarget section */")
lines.append(f"\t\t{ids['target']} /* {PROJECT} */ = {{")
lines.append("\t\t\tisa = PBXNativeTarget;")
lines.append(
    f"\t\t\tbuildConfigurationList = {ids['config_target']} /* Build configuration list for PBXNativeTarget \"{PROJECT}\" */;"
)
lines.append("\t\t\tbuildPhases = (")
lines.append(f"\t\t\t\t{ids['sources_phase']} /* Sources */,")
lines.append(f"\t\t\t\t{ids['frameworks_phase']} /* Frameworks */,")
lines.append(f"\t\t\t\t{ids['resources_phase']} /* Resources */,")
lines.append("\t\t\t);")
lines.append("\t\t\tbuildRules = ();")
lines.append("\t\t\tdependencies = ();")
lines.append(f"\t\t\tname = {PROJECT};")
lines.append(f"\t\t\tproductName = {PROJECT};")
lines.append(f"\t\t\tproductReference = {ids['product']} /* {PROJECT}.app */;")
lines.append("\t\t\tproductType = \"com.apple.product-type.application\";")
lines.append("\t\t};")
lines.append("/* End PBXNativeTarget section */")

lines.append("\n/* Begin PBXProject section */")
lines.append(f"\t\t{ids['project']} /* Project object */ = {{")
lines.append("\t\t\tisa = PBXProject;")
lines.append("\t\t\tattributes = {")
lines.append("\t\t\t\tBuildIndependentTargetsInParallel = 1;")
lines.append("\t\t\t\tLastSwiftUpdateCheck = 1500;")
lines.append("\t\t\t\tLastUpgradeCheck = 1500;")
lines.append("\t\t\t\tORGANIZATIONNAME = \"Spending Assistant\";")
lines.append("\t\t\t\tTargetAttributes = {")
lines.append(f"\t\t\t\t\t{ids['target']} = {{CreatedOnToolsVersion = 15.0;}};")
lines.append("\t\t\t\t};")
lines.append("\t\t\t};")
lines.append(
    f"\t\t\tbuildConfigurationList = {ids['config_project']} /* Build configuration list for PBXProject \"{PROJECT}\" */;"
)
lines.append("\t\t\tcompatibilityVersion = \"Xcode 14.0\";")
lines.append("\t\t\tdevelopmentRegion = tr;")
lines.append("\t\t\thasScannedForEncodings = 0;")
lines.append("\t\t\tknownRegions = (en, tr, Base);")
lines.append(f"\t\t\tmainGroup = {ids['main_group']};")
lines.append(f"\t\t\tproductRefGroup = {ids['products_group']} /* Products */;")
lines.append(f"\t\t\tprojectDirPath = \"\";")
lines.append(f"\t\t\tprojectRoot = \"\";")
lines.append(f"\t\t\ttargets = ({ids['target']} /* {PROJECT} */,);")
lines.append("\t\t};")
lines.append("/* End PBXProject section */")

lines.append("\n/* Begin PBXResourcesBuildPhase section */")
lines.append(f"\t\t{ids['resources_phase']} /* Resources */ = {{")
lines.append("\t\t\tisa = PBXResourcesBuildPhase;")
lines.append("\t\t\tbuildActionMask = 2147483647;")
lines.append(f"\t\t\tfiles = ({ids['assets_bf']} /* Assets.xcassets in Resources */,);")
lines.append("\t\t\trunOnlyForDeploymentPostprocessing = 0;")
lines.append("\t\t};")
lines.append("/* End PBXResourcesBuildPhase section */")

lines.append("\n/* Begin PBXSourcesBuildPhase section */")
lines.append(f"\t\t{ids['sources_phase']} /* Sources */ = {{")
lines.append("\t\t\tisa = PBXSourcesBuildPhase;")
lines.append("\t\t\tbuildActionMask = 2147483647;")
lines.append("\t\t\tfiles = (")
for i in range(len(swift_files)):
    lines.append(f"\t\t\t\t{ids[f'bf_{i}']} /* {swift_files[i].name} in Sources */,")
lines.append("\t\t\t);")
lines.append("\t\t\trunOnlyForDeploymentPostprocessing = 0;")
lines.append("\t\t};")
lines.append("/* End PBXSourcesBuildPhase section */")

lines.append("\n/* Begin XCBuildConfiguration section */")
for key, name, is_project, is_debug in [
    ("debug_t", "Debug", False, True),
    ("release_t", "Release", False, False),
    ("debug_p", "Debug", True, True),
    ("release_p", "Release", True, False),
]:
    lines.append(f"\t\t{ids[key]} /* {name} */ = {{")
    lines.append("\t\t\tisa = XCBuildConfiguration;")
    lines.append("\t\t\tbuildSettings = {")
    if is_project:
        lines.append(PROJECT_DEBUG_SETTINGS if is_debug else PROJECT_RELEASE_SETTINGS)
    else:
        lines.append(TARGET_DEBUG_SETTINGS)
        if is_debug:
            lines.append("\t\t\t\tIPHONEOS_DEPLOYMENT_TARGET = 17.0;")
            lines.append("\t\t\t\tSWIFT_OPTIMIZATION_LEVEL = \"-Onone\";")
        else:
            lines.append("\t\t\t\tIPHONEOS_DEPLOYMENT_TARGET = 17.0;")
    lines.append("\t\t\t};")
    lines.append(f"\t\t\tname = {name};")
    lines.append("\t\t};")

lines.append("/* End XCBuildConfiguration section */")

lines.append("\n/* Begin XCConfigurationList section */")
lines.append(
    f"\t\t{ids['config_target']} /* Build configuration list for PBXNativeTarget \"{PROJECT}\" */ = {{"
)
lines.append("\t\t\tisa = XCConfigurationList;")
lines.append(
    f"\t\t\tbuildConfigurations = ({ids['debug_t']} /* Debug */, {ids['release_t']} /* Release */,);"
)
lines.append("\t\t\tdefaultConfigurationIsVisible = 0;")
lines.append("\t\t\tdefaultConfigurationName = Release;")
lines.append("\t\t};")
lines.append(
    f"\t\t{ids['config_project']} /* Build configuration list for PBXProject \"{PROJECT}\" */ = {{"
)
lines.append("\t\t\tisa = XCConfigurationList;")
lines.append(
    f"\t\t\tbuildConfigurations = ({ids['debug_p']} /* Debug */, {ids['release_p']} /* Release */,);"
)
lines.append("\t\t\tdefaultConfigurationIsVisible = 0;")
lines.append("\t\t\tdefaultConfigurationName = Release;")
lines.append("\t\t};")
lines.append("/* End XCConfigurationList section */")

lines.append("\t};")
lines.append(f"\trootObject = {ids['project']} /* Project object */;")
lines.append("}")

out_dir = ROOT / f"{PROJECT}.xcodeproj"
out_dir.mkdir(exist_ok=True)
(out_dir / "project.pbxproj").write_text("\n".join(lines) + "\n", encoding="utf-8")

# Shared scheme
scheme_dir = out_dir / "xcshareddata" / "xcschemes"
scheme_dir.mkdir(parents=True, exist_ok=True)
scheme_xml = f"""<?xml version="1.0" encoding="UTF-8"?>
<Scheme
   LastUpgradeVersion = "1500"
   version = "1.7">
   <BuildAction
      parallelizeBuildables = "YES"
      buildImplicitDependencies = "YES">
      <BuildActionEntries>
         <BuildActionEntry
            buildForTesting = "YES"
            buildForRunning = "YES"
            buildForProfiling = "YES"
            buildForArchiving = "YES"
            buildForAnalyzing = "YES">
            <BuildableReference
               BuildableIdentifier = "primary"
               BlueprintIdentifier = "{ids['target']}"
               BuildableName = "{PROJECT}.app"
               BlueprintName = "{PROJECT}"
               ReferencedContainer = "container:{PROJECT}.xcodeproj">
            </BuildableReference>
         </BuildActionEntry>
      </BuildActionEntries>
   </BuildAction>
   <TestAction
      buildConfiguration = "Debug"
      selectedDebuggerIdentifier = "Xcode.DebuggerFoundation.Debugger.LLDB"
      selectedLauncherIdentifier = "Xcode.DebuggerFoundation.Launcher.LLDB"
      shouldUseLaunchSchemeArgsEnv = "YES"
      shouldAutocreateTestPlan = "YES">
   </TestAction>
   <LaunchAction
      buildConfiguration = "Debug"
      selectedDebuggerIdentifier = "Xcode.DebuggerFoundation.Debugger.LLDB"
      selectedLauncherIdentifier = "Xcode.DebuggerFoundation.Launcher.LLDB"
      launchStyle = "0"
      useCustomWorkingDirectory = "NO"
      ignoresPersistentStateOnLaunch = "NO"
      debugDocumentVersioning = "YES"
      debugServiceExtension = "internal"
      allowLocationSimulation = "YES">
      <BuildableProductRunnable
         runnableDebuggingMode = "0">
         <BuildableReference
            BuildableIdentifier = "primary"
            BlueprintIdentifier = "{ids['target']}"
            BuildableName = "{PROJECT}.app"
            BlueprintName = "{PROJECT}"
            ReferencedContainer = "container:{PROJECT}.xcodeproj">
         </BuildableReference>
      </BuildableProductRunnable>
   </LaunchAction>
   <ProfileAction
      buildConfiguration = "Release"
      shouldUseLaunchSchemeArgsEnv = "YES"
      savedToolIdentifier = ""
      useCustomWorkingDirectory = "NO"
      debugDocumentVersioning = "YES">
      <BuildableProductRunnable
         runnableDebuggingMode = "0">
         <BuildableReference
            BuildableIdentifier = "primary"
            BlueprintIdentifier = "{ids['target']}"
            BuildableName = "{PROJECT}.app"
            BlueprintName = "{PROJECT}"
            ReferencedContainer = "container:{PROJECT}.xcodeproj">
         </BuildableReference>
      </BuildableProductRunnable>
   </ProfileAction>
   <AnalyzeAction
      buildConfiguration = "Debug">
   </AnalyzeAction>
   <ArchiveAction
      buildConfiguration = "Release"
      revealArchiveInOrganizer = "YES">
   </ArchiveAction>
</Scheme>
"""
(scheme_dir / f"{PROJECT}.xcscheme").write_text(scheme_xml, encoding="utf-8")

print(f"Wrote {out_dir / 'project.pbxproj'} ({len(swift_files)} Swift files)")
print(f"Wrote {scheme_dir / f'{PROJECT}.xcscheme'}")
