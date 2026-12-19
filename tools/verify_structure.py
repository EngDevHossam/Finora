#!/usr/bin/env python3
"""No dependencies. Static Xcode project and archive source membership audit."""
from pathlib import Path
import re, json, xml.etree.ElementTree as ET
root = Path(__file__).resolve().parents[1]
raw = (root / "Finora.xcodeproj/project.pbxproj").read_text()
tokens = re.findall(r'"(?:\\.|[^"\\])*"|[{}();=,]|[A-Za-z0-9_.$<>/+-]+', raw[raw.index("{"):])
pos = 0
def next_token():
    global pos
    t = tokens[pos]; pos += 1; return t
def value():
    t = next_token()
    if t == "{":
        d = {}
        while tokens[pos] != "}":
            k = next_token(); assert next_token() == "="
            d[k] = value(); assert next_token() == ";"
        assert next_token() == "}"
        return d
    if t == "(":
        a = []
        while tokens[pos] != ")":
            a.append(value()); assert next_token() == ","
        assert next_token() == ")"
        return a
    return json.loads(t) if t.startswith('"') else t
project = value(); assert pos == len(tokens)
objects = project["objects"]; assert project["rootObject"] in objects
prj = objects[project["rootObject"]]
assert prj["isa"] == "PBXProject"
assert len(prj["targets"]) == 3
for ident, data in objects.items():
    for k in ["children", "targets", "buildPhases", "files", "dependencies", "buildConfigurations", "packageProductDependencies", "packageReferences"]:
        for ref in data.get(k, []): assert ref in objects, (ident, k, ref)
    for k in ["fileRef", "productRef", "buildConfigurationList", "mainGroup", "productRefGroup", "target", "targetProxy", "containerPortal", "remoteGlobalIDString", "productReference", "package"]:
        if k in data: assert data[k] in objects, (ident, k, data[k])
    if data["isa"] == "PBXFileReference" and data.get("sourceTree") == "SOURCE_ROOT":
        assert (root / data["path"]).exists(), data["path"]
    if data["isa"] == "XCLocalSwiftPackageReference":
        assert (root / data["relativePath"] / "Package.swift").is_file()
for target_id in prj["targets"]:
    target = objects[target_id]
    sources = [objects[item] for item in target["buildPhases"] if objects[item]["isa"] == "PBXSourcesBuildPhase"][0]
    paths = {objects[objects[x]["fileRef"]]["path"] for x in sources["files"]}
    expected = {str(p.relative_to(root)) for p in (root / target["name"]).rglob("*.swift")}
    assert paths == expected, (target["name"], paths ^ expected)
    print(target["name"], len(paths), "Swift source files verified in build phase")
scheme = ET.parse(root / "Finora.xcodeproj/xcshareddata/xcschemes/Finora.xcscheme")
for b in scheme.iter("BuildableReference"): assert b.attrib["BlueprintIdentifier"] in prj["targets"]
for p in (root / "Finora/Resources/Assets.xcassets").rglob("Contents.json"):
    data = json.loads(p.read_text())
    for image in data.get("images", []):
        if "filename" in image: assert (p.parent / image["filename"]).is_file()
screens = list((root / "Finora/Features").glob("*Screen.swift"))
tests = sum(len(re.findall(r"func test\w+\(", p.read_text())) for p in root.rglob("*Tests.swift"))
print(f"{len(screens)} feature screens, {tests} test methods; OpenStep project, local package, scheme and asset references valid.")
