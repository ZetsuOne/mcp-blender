"""Create an ocean-blue metallic UV sphere and start the MCP for Blender socket."""
import bpy


def build_sphere():
    cube = bpy.data.objects.get("Cube")
    if cube is not None:
        bpy.data.objects.remove(cube, do_unlink=True)

    if "OceanBlueSphere" in bpy.data.objects:
        return bpy.data.objects["OceanBlueSphere"]

    bpy.ops.mesh.primitive_uv_sphere_add(
        segments=64,
        ring_count=32,
        radius=1.0,
        location=(0.0, 0.0, 0.0),
    )
    sphere = bpy.context.active_object
    sphere.name = "OceanBlueSphere"
    bpy.ops.object.shade_smooth()

    mat = bpy.data.materials.get("OceanBlueMetal")
    if mat is None:
        mat = bpy.data.materials.new(name="OceanBlueMetal")
        mat.use_nodes = True
        bsdf = mat.node_tree.nodes.get("Principled BSDF")
        if bsdf is None:
            bsdf = mat.node_tree.nodes.new("ShaderNodeBsdfPrincipled")
        # Ocean blue ~ #0077BE
        bsdf.inputs["Base Color"].default_value = (0.0, 0.345, 0.655, 1.0)
        bsdf.inputs["Metallic"].default_value = 1.0
        bsdf.inputs["Roughness"].default_value = 0.18

    if sphere.data.materials:
        sphere.data.materials[0] = mat
    else:
        sphere.data.materials.append(mat)

    print("Created OceanBlueSphere with OceanBlueMetal material")
    return sphere


def start_mcp_server():
    try:
        scene = bpy.context.scene
        if not hasattr(scene, "blendermcp_port"):
            print("MCP addon not enabled")
            return None
        bpy.ops.blendermcp.start_server()
        print(f"MCP server running={scene.blendermcp_server_running} port={scene.blendermcp_port}")
    except Exception as exc:
        print(f"Could not start MCP server: {exc}")
    return None


build_sphere()
# Addon UI/operators need a short delay after startup --python
bpy.app.timers.register(start_mcp_server, first_interval=1.5)
