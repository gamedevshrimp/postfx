components {
  id: "custom_rt"
  component: "/postfx/custom_rt/custom_rt.script"
}
embedded_components {
  id: "model"
  type: "model"
  data: "mesh: \"/builtins/assets/gltf/quad.gltf\"\n"
  "name: \"{{NAME}}\"\n"
  "materials {\n"
  "  name: \"default\"\n"
  "  material: \"/postfx/custom_rt/material/custom_rt.material\"\n"
  "}\n"
  ""
}
