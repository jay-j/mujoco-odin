// Copyright 2025 DeepMind Technologies Limited
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//     http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.
package mujoco

rfContext :: struct {}
rfTexture :: struct {}
rfMesh :: struct {}
rfScene :: struct {}
rfLight :: struct {}
rfRenderable :: struct {}
rfRenderTarget :: struct {}

// Callback function type for rendering operations.
rfCallback :: proc "c" (user_data: rawptr)

// Underlying graphics API to use for rendering.
rGraphicsApi :: enum u32 {
	DEFAULT = 0, // default (platform-dependent)
	OPENGL  = 1, // desktop, mobile (GLES), web (WebGL)
	VULKAN  = 2, // vulkan
}

// Parameters for creating filament graphics context (mjrfContext).
rfContextConfig :: struct {
	graphics_api:       i32,    // rendering graphics API [mjrGraphicsApi]
	software_rendering: b8,     // force backend to use software rendering
	native_window:      rawptr, // platform-dependent window handle (or nullptr for windowless)
}


when ODIN_OS == .Windows {
	foreign import lib "mujoco.dll"
} else when ODIN_OS == .Darwin {
	foreign import lib "libmujoco.4.1.0.dylib"
} else {
	foreign import lib "libmujoco.so.4.1.0"
}
@(default_calling_convention = "c", link_prefix = "mj")
foreign lib {
	// Initializes the mjrfContextConfig to default values.
	rf_defaultContextConfig :: proc(config: ^rfContextConfig) ---

	// Creates a filament rendering context.
	rf_createContext :: proc(config: ^rfContextConfig) -> ^rfContext ---

	// Destroys the filament rendering context.
	rf_destroyContext :: proc(ctx: ^rfContext) ---

	// Gets active renderer information for the given filament context.
	rf_getRendererInfo :: proc(ctx: ^rfContext, info: ^rRendererInfo) ---
}

// High-level control for how to draw objects in the scene.
rDrawMode :: enum u32 {
	DEFAULT               = 0, // default colors and lighting
	DEFAULT_NO_TEXTURES   = 1, // default, but without textures
	WIREFRAME             = 2, // wireframe rendering
	DEPTH                 = 3, // grayscale depth map
	ISLANDS               = 4, // color objects based on island and sleep state
	SEGMENTATION_BY_ID    = 5, // color objects based on segmentation id
	SEGMENTATION_BY_COLOR = 6, // generate visually distinct colors using segmentation id
}

// Rendering quality that affects performance and visual fidelity for different options.
rQuality :: enum u32 {
	LOW    = 0,
	MEDIUM = 1,
	HIGH   = 2,
	ULTRA  = 3,
}

// Tone mapping operators available to use.
rToneMapper :: enum u32 {
	LINEAR      = 0,
	PBR_NEUTRAL = 1,
	ACES        = 2,
	ACES_LEGACY = 3,
	FILMIC      = 4,
}

// Types of shadow algorithms available to use.
rShadowType :: enum u32 {
	NONE = 0,
	HARD = 1, // hard shadows (percentage-closer filtered)
	SOFT = 2, // soft shadows (percentage-closer soft shadows)
}

// Types of ambient occlusion algorithms available to use.
rAmbientOcclusionType :: enum u32 {
	NONE         = 0,
	SCALABLE     = 1, // scalable ambient occlusion (appoximate)
	GROUND_TRUTH = 2, // ground truth based ambient occlusion (accurate)
}

// Types of dithering algorithms available to use.
rDitheringType :: enum u32 {
	NONE     = 0,
	TEMPORAL = 1, // temporal dithering
}

// Rendering options for controlling shadows.
rfShadowOpts :: struct {
	type: i32, // shadow algorithm type [mjrShadowType]; defaults to hard
}

@(default_calling_convention = "c", link_prefix = "mj")
foreign lib {
	// Initializes the mjrfShadowOpts to default values.
	rf_defaultShadowOpts :: proc(opts: ^rfShadowOpts) ---
}

// Rendering options for how material properties are interpreted.
rfMaterialOpts :: struct {
	rgb_color_type:  i32, // color space for material.color [mjrColorSpace]
	enable_textures: b8,  // whether or not to display textures
}

@(default_calling_convention = "c", link_prefix = "mj")
foreign lib {
	// Initializes the mjrfMaterialOpts to default values.
	rf_defaultMaterialOpts :: proc(opts: ^rfMaterialOpts) ---
}

// Rendering options that adds an additional "headlight" to the scene.
rfHeadlightOpts :: struct {
	enable:    b8,  // whether or not to enable the headlight
	intensity: f32, // headlight intensity, defaults to 100,000
}

@(default_calling_convention = "c", link_prefix = "mj")
foreign lib {
	// Initializes the mjrfHeadlightOpts to default values.
	rf_defaultHeadlightOpts :: proc(opts: ^rfHeadlightOpts) ---
}

// Rendering options for skybox.
rfSkyboxOpts :: struct {
	enable: b8, // enables skybox rendering, enabled by default
}

@(default_calling_convention = "c", link_prefix = "mj")
foreign lib {
	// Initializes the mjrfSkyboxOpts to default values.
	rf_defaultSkyboxOpts :: proc(opts: ^rfSkyboxOpts) ---
}

// Rendering options for haze effects.
rfHazeOpts :: struct {
	enable: b8,     // enables haze effects; enabled by default
	color:  [4]f32, // haze color; defaults to white
	ratio:  f32,    // distance-to-horizon ratio covered by haze; defaults to 0.3
	slices: i32,    // number of slices for haze cone; defaults to 28
}

@(default_calling_convention = "c", link_prefix = "mj")
foreign lib {
	// Initializes the mjrfHazeOpts to default values.
	rf_defaultHazeOpts :: proc(opts: ^rfHazeOpts) ---
}

// Rendering options for fog effects.
rfFogOpts :: struct {
	enable:         b8,     // enables fog effects
	color:          [3]f32, // fog color; defaults to white
	density:        f32,    // fog density; defaults to 0.1
	max_opacity:    f32,    // maximum opacity of the fog [0, 1]; defaults to 1.0
	distance:       f32,    // distance between camera and fog start
	cutoff:         f32,    // point at which fog is no longer rendered; defaults to infinity
	height:         f32,    // height of the fog floor
	height_falloff: f32,    // fog dissipation with altitude; defaults to 1.0
}

@(default_calling_convention = "c", link_prefix = "mj")
foreign lib {
	// Initializes the mjrfFogOpts to default values.
	rf_defaultFogOpts :: proc(opts: ^rfFogOpts) ---
}

// Rendering options for bloom effects.
rfBloomOpts :: struct {
	enable:     b8,  // enables bloom effects
	quality:    i32, // quality [mjrQuality]
	strength:   f32, // bloom strength [0, 1]; defaults to 0.1
	levels:     i32, // number of blur levels; defaults to 6
	lens_flare: b8,  // render screen-space lens flare
	starburst:  b8,  // render starburst on lens flare
}

@(default_calling_convention = "c", link_prefix = "mj")
foreign lib {
	// Initializes the mjrfBloomOpts to default values.
	rf_defaultBloomOpts :: proc(opts: ^rfBloomOpts) ---
}

// Rendering options for vignette effects.
rfVignetteOpts :: struct {
	enable:    b8,     // enables vignette effects
	color:     [4]f32, // vignette color
	mid_point: f32,    // controls size of vignette [0, 1]; defaults to 0.5
	roundness: f32,    // shape rect (0), oval(0.5), circle(1) [0, 1]; defaults to 0.5
	feather:   f32,    // softening amount [0, 1]; defaults to 0.5
}

@(default_calling_convention = "c", link_prefix = "mj")
foreign lib {
	// Initializes the mjrfVignetteOpts to default values.
	rf_defaultVignetteOpts :: proc(opts: ^rfVignetteOpts) ---
}

// Rendering options for controlling reflections.
rfReflectionOpts :: struct {
	enable: b8, // enables reflections on planes; enabled by default
}

@(default_calling_convention = "c", link_prefix = "mj")
foreign lib {
	// Initializes the mjrfReflectionOpts to default values.
	rf_defaultReflectionOpts :: proc(opts: ^rfReflectionOpts) ---
}

// Rendering options for depth of field effects.
rfDepthOfFieldOpts :: struct {
	enable:                b8,  // enables depth of field
	blur_strength:         f32, // strength of blurring [0, 1]; defaults to 1.0
	focus_distance:        f32, // distance from camera to focal plane; defaults to 1.0
	aspect_ratio:          f32, // aspect ratio of the circle of confusion; defaults to 1.0
	max_aperture_diameter: f32, // maximum aperture diameter; defaults to 0.01
}

@(default_calling_convention = "c", link_prefix = "mj")
foreign lib {
	// Initializes the mjrfDepthOfFieldOpts to default values.
	rf_defaultDepthOfFieldOpts :: proc(opts: ^rfDepthOfFieldOpts) ---
}

// Rendering options for dithering effects.
rfDitheringOpts :: struct {
	type: i32, // dithering type [mjrDitheringType]; defaults to temporal
}

@(default_calling_convention = "c", link_prefix = "mj")
foreign lib {
	// Initializes the mjrfDitheringOpts to default values.
	rf_defaultDitheringOpts :: proc(opts: ^rfDitheringOpts) ---
}

// Rendering options for color grading.
rfColorGradingOpts :: struct {
	tone_mapper:        i32,    // tone mapping [mjrToneMapper]; defaults to pbr neutral
	output_color_space: i32,    // output color space [mjrColorSpace]; defaults to srgb
	exposure:           f32,    // exposure adjustment, in stops
	night_adaptation:   f32,    // scotopic adaptation factor [0, 1]
	contrast:           f32,    // contrast adjustment [0, 2]; defaults to 1.0
	vibrance:           f32,    // vibrance adjustment [0, 2]; defaults to 1.0
	saturation:         f32,    // saturation adjustment [0, 2]; defaults to 1.0
	temperature:        f32,    // white balance temperature [-1, 1]
	tint:               f32,    // white balance tint [-1, 1]
	out_red:            [3]f32, // channel mixer red output [-2, 2]; defaults to [1, 0, 0]
	out_green:          [3]f32, // channel mixer green output [-2, 2]; defaults to [0, 1, 0]
	out_blue:           [3]f32, // channel mixer blue output [-2, 2]; defaults to [0, 0, 1]
	shadows:            [4]f32, // shadow color/luminance shift; defaults to [1, 1, 1, 0]
	midtones:           [4]f32, // midtone color/luminance shift; defaults to [1, 1, 1, 0]
	highlights:         [4]f32, // highlight color/luminance shift; defaults to [1, 1, 1, 0]
	tonal_ranges:       [4]f32, // tonal range boundaries; defaults to [0, 0.333, 0.550, 1]
	slope:              [3]f32, // ASC CDL slope; defaults to [1, 1, 1]
	offset:             [3]f32, // ASC CDL offset; defaults to [0, 0, 0]
	power:              [3]f32, // ASC CDL power; defaults to [1, 1, 1]
	shadow_gamma:       [3]f32, // gamma adjustment of shadows; defaults to [1, 1, 1]
	mid_point:          [3]f32, // shadows/highlights boundaries; defaults to [1, 1, 1]
	highlight_scale:    [3]f32, // scale of highlights; defaults to [1, 1, 1]
}

@(default_calling_convention = "c", link_prefix = "mj")
foreign lib {
	// Initializes the mjrfColorGradingOpts to default values.
	rf_defaultColorGradingOpts :: proc(opts: ^rfColorGradingOpts) ---
}

// Rendering options for antialiasing.
rfAntialiasingOpts :: struct {
	fxaa_enable:  b8,  // enable fast-approximate antialiasing; enabled by default
	tsaa_enable:  b8,  // enable temporal antialiasing
	msaa_samples: i32, // number of multisample antialiasing samples, 0 to disable
}

@(default_calling_convention = "c", link_prefix = "mj")
foreign lib {
	// Initializes the mjrfAntialiasingOpts to default values.
	rf_defaultAntialiasingOpts :: proc(opts: ^rfAntialiasingOpts) ---
}

// Rendering options for ambient occlusion.
rfAmbientOcclusionOpts :: struct {
	type:            rAmbientOcclusionType, // type; scalable by default [mjrAmbientOcclusionType]
	ssct_enable:     b8,                    // whether or not to enable screen space cone tracing
	strength:        f32,                   // ambient occlusion intensity [0, 1]; defaults to 1.0
	power:           f32,                   // power/contrast; defaults to 0.3
	quality:         rQuality,              // overall quality [mjrQuality]
	low_pass_filter: rQuality,              // smoothness quality; defaults to medium [mjrQuality]
	upsampling:      rQuality,              // upsampling quality [mjrQuality]
	radius:          f32,                   // radius in meters [0, ~10]; defaults to 1.0
	bent_normals:    b8,                    // enables bent normals
}

@(default_calling_convention = "c", link_prefix = "mj")
foreign lib {
	// Initializes the mjrfAmbientOcclusionOpts to default values.
	rf_defaultAmbientOcclusionOpts :: proc(opts: ^rfAmbientOcclusionOpts) ---
}

// Rendering options associated with a single rendering operation.
rfRenderOpts :: struct {
	ambient_occlusion: rfAmbientOcclusionOpts,
	antialiasing:      rfAntialiasingOpts,
	bloom:             rfBloomOpts,
	color_grading:     rfColorGradingOpts,
	depth_of_field:    rfDepthOfFieldOpts,
	dithering:         rfDitheringOpts,
	fog:               rfFogOpts,
	haze:              rfHazeOpts,
	headlight:         rfHeadlightOpts,
	material:          rfMaterialOpts,
	reflection:        rfReflectionOpts,
	shadow:            rfShadowOpts,
	skybox:            rfSkyboxOpts,
	vignette:          rfVignetteOpts,
	post_processing:   b8, // all post-processing effects; enabled by default
}

@(default_calling_convention = "c", link_prefix = "mj")
foreign lib {
	// Initializes the mjrfRenderOpts to default values.
	rf_defaultRenderOpts :: proc(opts: ^rfRenderOpts) ---

	// Configures the rendering options based on the parameters in an mjModel.
	rf_modelRenderOpts :: proc(opts: ^rfRenderOpts, model: ^Model) ---
}

// A single rendering operation.
rfRenderRequest :: struct {
	scene:               ^rfScene,        // scene to render
	camera:              rCamera,         // camera (viewpoint) from which to render scene
	viewport:            rRect,           // viewport (rect area) into which to render
	target:              ^rfRenderTarget, // target used for rendering (or nullptr for window rendering)
	draw_mode:           i32,             // method to use for drawing objects [mjrDrawMode]
	post_processing:     b8,              // enable post processing, enabled by default
	reflections:         b8,              // enable reflections, enabled by default
	shadows:             b8,              // enable shadows, enabled by default
	skybox:              b8,              // enable skybox rendering, enabled by default
	haze:                b8,              // enable horizon haze, enabled by default

	// The headlight is a directional light aligned with this request's camera. It
	// is a property of the request rather than of the scene, so that a scene
	// rendered from several cameras is not lit by any one of them.
	headlight:           b8,     // enable the headlight, disabled by default
	headlight_color:     [3]f32, // headlight color, RGB
	headlight_intensity: f32,    // headlight intensity, in lux
}

@(default_calling_convention = "c", link_prefix = "mj")
foreign lib {
	// Initializes the mjrfRenderRequest to default values.
	rf_defaultRenderRequest :: proc(request: ^rfRenderRequest) ---
}

// A single pixel read operation.
rfReadPixelsRequest :: struct {
	target:         ^rfRenderTarget, // render target from which to read the image pixels
	output:         rawptr,          // buffer into which the pixels will be stored
	num_bytes:      i64,             // size of output buffer
	read_completed: rfCallback,      // callback when read is complete; can use to free output
	user_data:      rawptr,          // user data for read_completed_callback
}

// A single pixel read operation.
rfReadRequest :: rfReadPixelsRequest

@(default_calling_convention = "c", link_prefix = "mj")
foreign lib {
	// Initializes the mjrfReadRequest to default values.
	rf_defaultReadRequest :: proc(request: ^rfReadRequest) ---
}

// Unique handle assigned to each render request; used to block until request is completed or query
// the status of the request.
rfFrameHandle :: u64

@(default_calling_convention = "c", link_prefix = "mj")
foreign lib {
	// Submits the given requests for rendering. Because rendering happens asynchronously, callers have
	// to submit both the render and read requests in the same call. Multiple requests and reads can be
	// submitted in a single call. These requests will be processed in order, so some care must be
	// taken. Firstly, requests should be grouped by target. Next, the combined area of the viewports
	// for all requests for a given target must be contained within the dimensions of the target itself.
	//
	// Callbacks will be invoked from within this function, though there is no guarantee on which
	// invocation of this function it will be done.
	rf_render :: proc(ctx: ^rfContext, req: ^rfRenderRequest, nreq: i32, read_req: ^rfReadRequest, nread_req: i32) -> rfFrameHandle ---

	// Waits for all rendering operations to complete for the given frame handle, triggering any
	// callbacks as needed.
	rf_waitForFrame :: proc(ctx: ^rfContext, frame: rfFrameHandle) ---

	// Flushes pending operations to the rendering backend and invokes any completed callbacks.
	rf_flush :: proc(ctx: ^rfContext) ---

	// Sets the clear color for the renderer.
	rf_setClearColor :: proc(ctx: ^rfContext, color: ^[3]f32) ---
}

// Information for a single frame of rendering.
rfFrameStats :: struct {
	frame_rate: f64, // frame rate, in frames per second
}

@(default_calling_convention = "c", link_prefix = "mj")
foreign lib {
	// Initializes the mjrFrameStats to default values.
	rf_defaultFrameStats :: proc(stats: ^rfFrameStats) ---

	// Returns the stats for the given frame but updating the given `stats_out`.
	rf_getFrameStats :: proc(ctx: ^rfContext, frame: rfFrameHandle, stats_out: ^rfFrameStats) ---
}

// Parameters for creating a texture (mjrfTexture).
rfTextureConfig :: struct {
	width:        i32,          // texture width or num of bytes for compressed data (e.g. KTX)
	height:       i32,          // texture height or 0 for compressed data (e.g. KTX)
	format:       rPixelFormat, // pixel format (e.g. RGB8, RGBA8, KTX, etc.) [mjrPixelFormat]
	color_space:  rColorSpace,  // color space (e.g. LINEAR, sRGB, etc.) [mjrColorSpace]
	sampler_type: rSamplerType, // texture sampler (e.g. 2D, cube, etc.) [mjrSamplerType]
}

@(default_calling_convention = "c", link_prefix = "mj")
foreign lib {
	// Initializes the mjrfTextureConfig to default values.
	rf_defaultTextureConfig :: proc(config: ^rfTextureConfig) ---

	// Creates a filament texture. Note that the texture will not be created on the GPU until
	// `mjrf_uploadTexture()` is called.
	rf_createTexture :: proc(ctx: ^rfContext, config: ^rfTextureConfig) -> ^rfTexture ---

	// Destroys the texture.
	rf_destroyTexture :: proc(texture: ^rfTexture) ---
}

// Binary data payload for an mjrfTexture.
rfTextureData :: struct {
	bytes:     rawptr,     // pointer to image data, or nullptr for empty texture
	num_bytes: i64,        // number of bytes in the image data
	release:   rfCallback, // callback when data has finished uploading
	user_data: rawptr,     // user data for release callback
}

@(default_calling_convention = "c", link_prefix = "mj")
foreign lib {
	// Initializes the mjrfTextureData to default values.
	rf_defaultTextureData :: proc(data: ^rfTextureData) ---

	// Uploads the given texture data to the texture.
	rf_uploadTexture :: proc(texture: ^rfTexture, data: ^rfTextureData) ---

	// Returns the width of the texture.
	rf_getTextureWidth :: proc(texture: ^rfTexture) -> i32 ---

	// Returns the height of the texture.
	rf_getTextureHeight :: proc(texture: ^rfTexture) -> i32 ---

	// Returns the sampler type (mjrSamplerType) used by the texture.
	// [returns: mjrSamplerType]
	rf_getTextureSamplerType :: proc(texture: ^rfTexture) -> rSamplerType ---
}

MAX_VERTEX_ATTRIBUTES :: 16

// Parameters describing a mesh (mjrfMesh).
rfMeshConfig :: struct {
	max_vertices:   i64,                  // maximum number of vertices
	max_indices:    i64,                  // maximum number of indices
	num_attributes: i32,                  // number of defined attributes
	attributes:     [16]rVertexAttribute, // per-vertex attribute information
	interleaved:    b8,                   // true if vertex attributes are interleaved
	index_type:     rIndexType,           // index data format (e.g. UINT16 or UINT32) [mjrIndexType]
	primitive_type: rMeshPrimitiveType,   // index interpretation (e.g. TRIANGLES) [mjrMeshPrimitiveType]
}

@(default_calling_convention = "c", link_prefix = "mj")
foreign lib {
	// Initializes the mjrfMeshConfig to default values.
	rf_defaultMeshConfig :: proc(config: ^rfMeshConfig) ---

	// Creates an empty mesh with the given config.
	rf_createMesh :: proc(ctx: ^rfContext, config: ^rfMeshConfig) -> ^rfMesh ---

	// Destroys the mesh.
	rf_destroyMesh :: proc(mesh: ^rfMesh) ---
}

// Binary data used for creating a mesh (mjrfMesh).
rfMeshData :: struct {
	num_vertices:   i64,        // number of vertices
	vertices:       [16]rawptr, // per-vertex attribute data arrays
	num_indices:    i64,        // number of indices
	indices:        rawptr,     // indices data array
	compute_bounds: b8,         // if true, compute bounds from vertex positions
	bounds_min:     [3]f32,     // min/max bounds; assume unset if bounds_min == bounds_max
	bounds_max:     [3]f32,
	release:        rfCallback, // callback when data has finished uploading
	user_data:      rawptr,     // user data for release callback
}

@(default_calling_convention = "c", link_prefix = "mj")
foreign lib {
	// Initializes the mjrfMeshData to default values.
	rf_defaultMeshData :: proc(data: ^rfMeshData) ---

	// Uploads the given mesh data to the mesh.
	rf_uploadMesh :: proc(mesh: ^rfMesh, data: ^rfMeshData) ---
}

// Parameters for creating a scene (mjrfScene).
rfSceneParams :: struct {
	unused: i8, // ensure min size of 1 for C/C++ compatibility
}

@(default_calling_convention = "c", link_prefix = "mj")
foreign lib {
	// Initializes the mjrfSceneParams to default values.
	rf_defaultSceneParams :: proc(params: ^rfSceneParams) ---

	// Creates a scene with the given parameters.
	rf_createScene :: proc(ctx: ^rfContext, params: ^rfSceneParams) -> ^rfScene ---

	// Destroys the scene.
	rf_destroyScene :: proc(scene: ^rfScene) ---

	// Adds a light to the scene.
	rf_addSceneLight :: proc(scene: ^rfScene, light: ^rfLight) ---

	// Removes the light from the scene.
	rf_removeSceneLight :: proc(scene: ^rfScene, light: ^rfLight) ---

	// Adds a renderable to the scene.
	rf_addSceneRenderable :: proc(scene: ^rfScene, renderable: ^rfRenderable) ---

	// Removes the renderable from the scene.
	rf_removeSceneRenderable :: proc(scene: ^rfScene, renderable: ^rfRenderable) ---

	// Sets the skybox (cube texture) for the scene.
	rf_setSceneSkybox :: proc(scene: ^rfScene, texture: ^rfTexture) ---

	// Configures the scene based on the parameters in an mjModel.
	rf_configureSceneFromModel :: proc(scene: ^rfScene, model: ^Model) ---

	// Sets the number of multi-sample anti-aliasing samples; values <= 1 disable MSAA.
	rf_setSceneMsaa :: proc(scene: ^rfScene, samples: i32) ---
}

// Parameters for creating a light (mjrfLight).
rfLightParams :: struct {
	type:                rLightType, // type of light (e.g. spot, point, image, etc.) [mjrLightType]
	texture:             ^rfTexture, // texture; only for image lights
	color:               [3]f32,     // RGB color
	intensity:           f32,        // light intensity, in candela
	cast_shadow:         b8,         // if true, cast shadows
	range:               f32,        // effective range of light, in meters
	cutoff:              f32,        // spot light cone angle, in degrees
	softness:            f32,        // spot light edge softness, fraction of cone angle in [0, 1]
	shadow_map_size:     i32,        // size of shadow map texture, 0 to use default size
	bulb_radius:         f32,        // bulb radius, used for soft shadows
	image_diffuse_scale: f32,        // image light diffuse factor, default to 1.0
}

@(default_calling_convention = "c", link_prefix = "mj")
foreign lib {
	// Initializes the mjrfLightParams to default values.
	rf_defaultLightParams :: proc(params: ^rfLightParams) ---

	// Creates a light for the filament renderer.
	rf_createLight :: proc(ctx: ^rfContext, params: ^rfLightParams) -> ^rfLight ---

	// Destroys the light.
	rf_destroyLight :: proc(light: ^rfLight) ---

	// Activates or deactivates the light.
	rf_setLightActive :: proc(light: ^rfLight, active: b8) ---

	// Enables or disables whether or not the light casts shadows.
	rf_setLightCastShadow :: proc(light: ^rfLight, enabled: b8) ---

	// Sets the RGB color of the light.
	rf_setLightColor :: proc(light: ^rfLight, color: ^[3]f32) ---

	// Sets the intensity of the light, in candela.
	rf_setLightIntensity :: proc(light: ^rfLight, intensity: f32) ---

	// Sets the effective range of the light, in meters.
	rf_setLightRange :: proc(light: ^rfLight, range: f32) ---

	// Sets the cutoff angle of the light, in degrees. Only used for spot lights.
	rf_setLightCutoff :: proc(light: ^rfLight, cutoff: f32) ---

	// Sets the softness of the light, in the range [0, 1]. Only used for spot lights.
	rf_setLightSoftness :: proc(light: ^rfLight, softness: f32) ---

	// Sets the radius of the light bulb.
	rf_setLightBulbRadius :: proc(light: ^rfLight, radius: f32) ---

	// Sets the resolution of the light's shadow map, in texels.
	rf_setLightShadowMapSize :: proc(light: ^rfLight, map_size: i32) ---

	// Sets the position and direction of the light.
	rf_setLightPose :: proc(light: ^rfLight, position: ^[3]f32, direction: ^[3]f32) ---

	// Returns the type of the light (mjrLightType).
	rf_getLightType :: proc(light: ^rfLight) -> rLightType ---
}

// Material properties for a renderable (mjrfRenderable).
rfMaterial :: struct {
	color:                [4]f32,      // object color; defaults to white
	segmentation_id:      i32,         // ID for segmentation rendering; maps to RGB8 (lower 24 bits)
	island_id:            i32,         // ID to which the renderable belongs
	sleep_state:          tSleepState, // sleep state of the renderable [mjtSleepState]
	uv_scale:             [3]f32,      // scale applied to UV coordinates; defaults to (1,1,1)
	uv_offset:            [3]f32,      // offset applied to UV coordinates; defaults to (0,0,0)
	scissor:              [4]f32,      // if non-zero, applies scissor testing when rendering
	metallic:             f32,         // metallic factory [0, 1]; disabled if < 0
	roughness:            f32,         // roughness factor [0, 1]; disabled if < 0
	specular:             f32,         // specular factor [0, 1]; disabled if < 0
	glossiness:           f32,         // glossiness factor [0, 1]; disabled if < 0
	emissive:             f32,         // emissive/glow factor [0, 1]; disabled if < 0
	reflectance:          f32,         // blend factor for reflective surfaces [0, 1]; applies to planes
	decor:                b8,          // ux/decor element: unlit, drawn on the decor layer, no shadows
	selected:             b8,          // for "selected" ux elements, adds additional styling
	color_texture:        ^rfTexture,  // color/albedo texture (RGB8)
	opacity_texture:      ^rfTexture,  // opacity texture (A8)
	normal_texture:       ^rfTexture,  // normal map texture (RGB8)
	metallic_texture:     ^rfTexture,  // metallic map texture (R8)
	roughness_texture:    ^rfTexture,  // roughness map texture (R8)
	occlusion_texture:    ^rfTexture,  // ambient occlusion texture (R8)
	orm_texture:          ^rfTexture,  // occlusion/roughness/metallic texture (RGB8)
	emissive_texture:     ^rfTexture,  // emissive texture (RGB8)
	reflection_texture:   ^rfTexture,  // reflection texture (internal)
	reflection_normal:    [3]f32,      // mirror normal, gates reflection to front face (internal)
	reflection_view_proj: [16]f32,     // main camera view-proj for reflection UV mapping (internal)
	haze_ratio:           f32,         // horizon haze ratio [0, 1]; disabled if < 0 (internal)
}

@(default_calling_convention = "c", link_prefix = "mj")
foreign lib {
	// Initializes the mjrfMaterial to default values.
	rf_defaultMaterial :: proc(material: ^rfMaterial) ---
}

// Parameters for creating a renderable (mjrfRenderable).
rfRenderableParams :: struct {
	cast_shadow:    b8,  // if true, casts shadows
	receive_shadow: b8,  // if true, receives shadows
	blend_order:    u16, // controls draw order for transparent objects [0, 8]
}

@(default_calling_convention = "c", link_prefix = "mj")
foreign lib {
	// Initializes the mjrfRenderableParams to default values.
	rf_defaultRenderableParams :: proc(params: ^rfRenderableParams) ---

	// Creates a renderable with the given parameters.
	rf_createRenderable :: proc(ctx: ^rfContext, params: ^rfRenderableParams) -> ^rfRenderable ---

	// Destroys the renderable.
	rf_destroyRenderable :: proc(renderable: ^rfRenderable) ---

	// Sets the mesh of the renderable.
	rf_setRenderableMesh :: proc(renderable: ^rfRenderable, mesh: ^rfMesh, elem_offset: i32, elem_count: i32) ---

	// Sets the mesh of the renderable to a built-in mesh based on the geom type. Note: using the same
	// parameters (nstack, nslice, nquad) will have better performance as the internal mesh data can be
	// shared across renderables.
	// [type: mjtGeom]
	rf_setRenderableGeomMesh :: proc(renderable: ^rfRenderable, type: tGeom, nstack: i32, nslice: i32, nquad: i32) ---

	// Sets the material properties and textures of the renderable.
	rf_setRenderableMaterial :: proc(renderable: ^rfRenderable, material: ^rfMaterial) ---

	// Copies the material properties of the renderable into the given mjrfMaterial.
	rf_getRenderableMaterial :: proc(renderable: ^rfRenderable, material: ^rfMaterial) ---

	// Sets the position and rotation of the renderable.
	rf_setRenderablePose :: proc(renderable: ^rfRenderable, position: ^[3]f32, rotation: ^[9]f32) ---

	// Sets the size of the renderable. Note that, for most renderables, this is equivalent to setting
	// the scale. However, for some geom-based renderables, the size scale is not applied uniformly
	// (e.g. the spherical ends of a capsule are scaled such that they always remain spherical).
	rf_setRenderableSize :: proc(renderable: ^rfRenderable, size: ^[3]f32) ---

	// Enables or disables whether or not the renderable casts shadows.
	rf_setRenderableCastShadow :: proc(renderable: ^rfRenderable, enabled: b8) ---
}

// Parameters for creating a render target (mjrfRenderTarget).
rfRenderTargetConfig :: struct {
	width:        i32, // texture width
	height:       i32, // texture height
	color_format: i32, // pixel format for color buffer [mjrPixelFormat]
	depth_format: i32, // pixel format for depth buffer [mjrPixelFormat]
}

@(default_calling_convention = "c", link_prefix = "mj")
foreign lib {
	// Initializes the mjrfRenderTargetConfig to default values.
	rf_defaultRenderTargetConfig :: proc(config: ^rfRenderTargetConfig) ---

	// Creates a render target for the filament renderer.
	rf_createRenderTarget :: proc(ctx: ^rfContext, config: ^rfRenderTargetConfig) -> ^rfRenderTarget ---

	// Destroys the render target.
	rf_destroyRenderTarget :: proc(render_target: ^rfRenderTarget) ---

	// Resizes the render target to the given width and height.
	rf_resizeRenderTarget :: proc(render_target: ^rfRenderTarget, width: i32, height: i32) ---
}
