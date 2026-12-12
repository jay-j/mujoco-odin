// Copyright 2021 DeepMind Technologies Limited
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

MINVAL :: 1E-15 // minimum value in any denominator
MAXVAL :: 1E+10 // maximum value in qpos, qvel, qacc

// ratio of circumference to diameter
PI :: 3.14159265358979323846

b8 :: bool // used for boolean values

Disable_Bit :: enum u32 {
	CONSTRAINT   = 0,  // entire constraint solver
	EQUALITY     = 1,  // equality constraints
	FRICTIONLOSS = 2,  // joint and tendon frictionloss constraints
	LIMIT        = 3,  // joint and tendon limit constraints
	CONTACT      = 4,  // contact constraints
	SPRING       = 5,  // passive spring forces
	DAMPER       = 6,  // passive damping forces
	GRAVITY      = 7,  // gravitational forces
	CLAMPCTRL    = 8,  // clamp control to specified range
	WARMSTART    = 9,  // warmstart constraint solver
	FILTERPARENT = 10, // remove collisions with parent body
	ACTUATION    = 11, // apply actuation forces
	REFSAFE      = 12, // integrator safety: make ref[0]>=2*timestep
	SENSOR       = 13, // sensors
	MIDPHASE     = 14, // mid-phase collision filtering
	EULERDAMP    = 15, // implicit integration of joint damping in Euler integrator
	AUTORESET    = 16, // automatic reset when numerical issues are detected
	NATIVECCD    = 17, // native convex collision detection
	ISLAND       = 18, // constraint island discovery
	MULTICCD     = 19, // multiple CCD contact points
}

//---------------------------------- enum types (mjModel) ------------------------------------------
tDisableBit :: bit_set[Disable_Bit;u32] // disable default feature bitflags

Enable_Bit :: enum u32 {
	OVERRIDE    = 0, // override contact parameters
	ENERGY      = 1, // energy computation
	FWDINV      = 2, // record solver statistics
	INVDISCRETE = 3, // discrete-time inverse dynamics
	SLEEP       = 4, // sleeping
	DIAGEXACT   = 5, // exact diagonal of constraint inertia
	IPC         = 6, // IPC flex contact mode of the discrete integrator
	SPECULATIVE = 7, // speculative contacts
}

tEnableBit :: bit_set[Enable_Bit;u32] // enable optional feature bitflags

tJoint :: enum u32 {
	FREE  = 0, // global position and orientation (quat)       (7)
	BALL  = 1, // orientation (quat) relative to parent        (4)
	SLIDE = 2, // sliding distance along body-fixed axis       (1)
	HINGE = 3, // rotation angle (rad) around body-fixed axis  (1)
} // type of degree of freedom

tGeom :: enum u32 {
	// regular geom types
	GEOM_PLANE     = 0, // plane
	GEOM_HFIELD    = 1, // height field
	GEOM_SPHERE    = 2, // sphere
	GEOM_CAPSULE   = 3, // capsule
	GEOM_ELLIPSOID = 4, // ellipsoid
	GEOM_CYLINDER  = 5, // cylinder
	GEOM_BOX       = 6, // box
	GEOM_MESH      = 7, // mesh
	GEOM_SDF       = 8, // signed distance field
	NGEOMTYPES     = 9, // number of regular geom types

	// rendering-only geom types: not used in mjModel, not counted in mjNGEOMTYPES
	GEOM_ARROW     = 100,  // arrow
	GEOM_ARROW1    = 101,  // arrow without wedges
	GEOM_ARROW2    = 102,  // arrow in both directions
	GEOM_LINE      = 103,  // line
	GEOM_LINEBOX   = 104,  // box with line edges
	GEOM_FLEX      = 105,  // flex
	GEOM_SKIN      = 106,  // skin
	GEOM_LABEL     = 107,  // text label
	GEOM_TRIANGLE  = 108,  // triangle
	GEOM_DISC      = 109,  // disc or annulus (outer, inner radius)
	GEOM_NONE      = 1001, // missing geom type
} // type of geometric shape

tProjection :: enum u32 {
	PERSPECTIVE  = 0, // perspective
	ORTHOGRAPHIC = 1, // orthographic
	FISHEYE      = 2, // fisheye (Kannala-Brandt)
} // type of camera projection

tCamLight :: enum u32 {
	FIXED         = 0, // pos and rot fixed in body
	TRACK         = 1, // pos tracks body, rot fixed in global
	TRACKCOM      = 2, // pos tracks subtree com, rot fixed in body
	TARGETBODY    = 3, // pos fixed in body, rot tracks target body
	TARGETBODYCOM = 4, // pos fixed in body, rot tracks target subtree com
} // tracking mode for camera and light

tLightType :: enum u32 {
	SPOT        = 0, // spot
	DIRECTIONAL = 1, // directional
	POINT       = 2, // point
	IMAGE       = 3, // image-based
} // type of light

tTexture :: enum u32 {
	_2D    = 0, // 2d texture, suitable for planes and hfields
	CUBE   = 1, // cube texture, suitable for all other geom types
	SKYBOX = 2, // cube texture used as skybox
} // type of texture

tTextureRole :: enum u32 {
	TEXROLE_USER      = 0, // unspecified
	TEXROLE_RGB       = 1, // base color (albedo)
	TEXROLE_OCCLUSION = 2, // ambient occlusion
	TEXROLE_ROUGHNESS = 3, // roughness
	TEXROLE_METALLIC  = 4, // metallic
	TEXROLE_NORMAL    = 5, // normal (bump) map
	TEXROLE_OPACITY   = 6, // opacity
	TEXROLE_EMISSIVE  = 7, // light emission
	TEXROLE_RGBA      = 8, // base color, opacity
	TEXROLE_ORM       = 9, // occlusion, roughness, metallic
	NTEXROLE          = 10,
} // role of texture map in rendering

tColorSpace :: enum u32 {
	AUTO   = 0, // attempts to autodetect color space, defaults to linear
	LINEAR = 1, // linear color space
	SRGB   = 2, // standard RGB color space
} // type of color space encoding

tIntegrator :: enum u32 {
	EULER        = 0, // semi-implicit Euler
	RK4          = 1, // 4th-order Runge Kutta
	IMPLICIT     = 2, // implicit in velocity
	IMPLICITFAST = 3, // implicit in velocity, no rne derivative
	DISCRETE     = 4, // discrete step map: constraint solve in the effective metric
} // integrator mode

tCone :: enum u32 {
	PYRAMIDAL = 0, // pyramidal
	ELLIPTIC  = 1, // elliptic
} // type of friction cone

tJacobian :: enum u32 {
	DENSE  = 0, // dense
	SPARSE = 1, // sparse
	AUTO   = 2, // dense if nv<60, sparse otherwise
} // type of constraint Jacobian

tSolver :: enum u32 {
	PGS    = 0, // PGS    (dual)
	CG     = 1, // CG     (primal)
	NEWTON = 2, // Newton (primal)
} // constraint solver algorithm

tEq :: enum u32 {
	CONNECT    = 0, // connect two bodies at a point (ball joint)
	WELD       = 1, // fix relative position and orientation of two bodies
	JOINT      = 2, // couple the values of two scalar joints with cubic
	TENDON     = 3, // couple the lengths of two tendons with cubic
	FLEX       = 4, // fix all edge lengths of a flex
	FLEXVERT   = 5, // unsupported, will cause an error if used
	FLEXSTRAIN = 6, // constrain strain of a trilinear/quadratic flex (B-bar)
	DISTANCE   = 7, // unsupported, will cause an error if used
} // type of equality constraint

tTendon :: enum u32 {
	FIXED   = 0, // linear combination of joint coordinates
	SPATIAL = 1, // path through sites, around geoms
} // type of tendon

tWrap :: enum u32 {
	NONE     = 0, // null object
	JOINT    = 1, // constant moment arm
	PULLEY   = 2, // pulley used to split tendon
	SITE     = 3, // pass through site
	SPHERE   = 4, // wrap around sphere
	CYLINDER = 5, // wrap around (infinite) cylinder
	SPOOL    = 6, // wind around cylinder on a hinge, any number of turns
} // type of tendon wrap object

tTrn :: enum u32 {
	JOINT         = 0,    // force on joint
	JOINTINPARENT = 1,    // force on joint, expressed in parent frame
	SLIDERCRANK   = 2,    // force via slider-crank linkage
	TENDON        = 3,    // force on tendon
	SITE          = 4,    // force on site
	BODY          = 5,    // adhesion force on a body's geoms
	SO3           = 6,    // torque on a relative orientation (3 force outputs)
	UNDEFINED     = 1000, // undefined transmission type
} // type of actuator transmission

tDyn :: enum u32 {
	NONE        = 0, // no internal dynamics; ctrl specifies force
	INTEGRATOR  = 1, // integrator: da/dt = u
	FILTER      = 2, // linear filter: da/dt = (u-a) / tau
	FILTEREXACT = 3, // linear filter: da/dt = (u-a) / tau, with exact integration
	MUSCLE      = 4, // piecewise linear filter with two time constants
	DCMOTOR     = 5, // DC motor electrical dynamics
	PID         = 6, // PID controller states: slew, integral
	USER        = 7, // user-defined dynamics type
} // type of actuator dynamics

tGain :: enum u32 {
	FIXED   = 0, // fixed gain
	AFFINE  = 1, // const + kp*length + kv*velocity
	MUSCLE  = 2, // muscle FLV curve computed by mju_muscleGain()
	DCMOTOR = 3, // DC motor gain: K or K/R
	SO3     = 4, // geodesic servo on an SO3 transmission: force = kp * log(error)
	PID     = 5, // PID controller: position and velocity setpoint inputs
	USER    = 6, // user-defined gain type
} // type of actuator gain

tBias :: enum u32 {
	NONE    = 0, // no bias
	AFFINE  = 1, // const + kp*length + kv*velocity
	MUSCLE  = 2, // muscle passive force computed by mju_muscleBias()
	DCMOTOR = 3, // DC motor bias: back-EMF, cogging, LuGre friction
	SO3     = 4, // damping term of the SO3 geodesic servo
	USER    = 5, // user-defined bias type
} // type of actuator bias

tCtrlChart :: enum u32 {
	EXPMAP = 1, // exponential-map orientation target: 3 controls
	QUAT   = 2, // quaternion orientation target: 4 controls
} // so3 input signature (actuator_ctrlspec): orientation chart

tCtrlInput :: enum u32 {
	POS      = 1,  // position setpoint input
	VEL      = 2,  // velocity setpoint input
	FF       = 4,  // feedforward input, in the actuator's output space
	VOLTAGE  = 8,  // raw terminal voltage input (dcmotor)
	NONE     = 16, // explicitly no inputs: purely passive (dcmotor)
	PRESSURE = 32, // pressure input (cylinder)
} // input signature (actuator_ctrlspec): present/declared inputs

tObj :: enum u32 {
	OBJ_UNKNOWN  = 0,  // unknown object type
	OBJ_BODY     = 1,  // body
	OBJ_XBODY    = 2,  // body, used to access regular frame instead of i-frame
	OBJ_JOINT    = 3,  // joint
	OBJ_DOF      = 4,  // dof
	OBJ_GEOM     = 5,  // geom
	OBJ_SITE     = 6,  // site
	OBJ_CAMERA   = 7,  // camera
	OBJ_LIGHT    = 8,  // light
	OBJ_FLEX     = 9,  // flex
	OBJ_MESH     = 10, // mesh
	OBJ_SKIN     = 11, // skin
	OBJ_HFIELD   = 12, // heightfield
	OBJ_TEXTURE  = 13, // texture
	OBJ_MATERIAL = 14, // material for rendering
	OBJ_PAIR     = 15, // geom pair to include
	OBJ_EXCLUDE  = 16, // body pair to exclude
	OBJ_EQUALITY = 17, // equality constraint
	OBJ_TENDON   = 18, // tendon
	OBJ_ACTUATOR = 19, // actuator
	OBJ_SENSOR   = 20, // sensor
	OBJ_NUMERIC  = 21, // numeric
	OBJ_TEXT     = 22, // text
	OBJ_TUPLE    = 23, // tuple
	OBJ_KEY      = 24, // keyframe
	OBJ_PLUGIN   = 25, // plugin instance
	NOBJECT      = 26, // number of object types

	// meta elements, do not appear in mjModel
	OBJ_FRAME    = 100, // frame
	OBJ_DEFAULT  = 101, // default
	OBJ_MODEL    = 102, // entire model
} // type of MujoCo object

tSensor :: enum u32 {
	// common robotic sensors, attached to a site
	TOUCH          = 0, // scalar contact normal forces summed over sensor zone
	ACCELEROMETER  = 1, // 3D linear acceleration, in local frame
	VELOCIMETER    = 2, // 3D linear velocity, in local frame
	GYRO           = 3, // 3D angular velocity, in local frame
	FORCE          = 4, // 3D force between site's body and its parent body
	TORQUE         = 5, // 3D torque between site's body and its parent body
	MAGNETOMETER   = 6, // 3D magnetometer
	RANGEFINDER    = 7, // scalar distance to nearest geom along z-axis
	CAMPROJECTION  = 8, // pixel coordinates of a site in the camera image

	// sensors related to scalar joints, tendons, actuators
	JOINTPOS       = 9,  // scalar joint position (hinge and slide only)
	JOINTVEL       = 10, // scalar joint velocity (hinge and slide only)
	TENDONPOS      = 11, // scalar tendon position
	TENDONVEL      = 12, // scalar tendon velocity
	ACTUATORPOS    = 13, // scalar actuator position
	ACTUATORVEL    = 14, // scalar actuator velocity
	ACTUATORFRC    = 15, // scalar actuator force
	JOINTACTFRC    = 16, // scalar actuator force, measured at the joint
	TENDONACTFRC   = 17, // scalar actuator force, measured at the tendon

	// sensors related to ball joints
	BALLQUAT       = 18, // 4D ball joint quaternion
	BALLANGVEL     = 19, // 3D ball joint angular velocity

	// joint and tendon limit sensors, in constraint space
	JOINTLIMITPOS  = 20, // joint limit distance-margin
	JOINTLIMITVEL  = 21, // joint limit velocity
	JOINTLIMITFRC  = 22, // joint limit force
	TENDONLIMITPOS = 23, // tendon limit distance-margin
	TENDONLIMITVEL = 24, // tendon limit velocity
	TENDONLIMITFRC = 25, // tendon limit force

	// sensors attached to an object with spatial frame: (x)body, geom, site, camera
	FRAMEPOS       = 26, // 3D position
	FRAMEQUAT      = 27, // 4D unit quaternion orientation
	FRAMEXAXIS     = 28, // 3D unit vector: x-axis of object's frame
	FRAMEYAXIS     = 29, // 3D unit vector: y-axis of object's frame
	FRAMEZAXIS     = 30, // 3D unit vector: z-axis of object's frame
	FRAMELINVEL    = 31, // 3D linear velocity
	FRAMEANGVEL    = 32, // 3D angular velocity
	FRAMELINACC    = 33, // 3D linear acceleration
	FRAMEANGACC    = 34, // 3D angular acceleration

	// sensors related to kinematic subtrees; attached to a body (which is the subtree root)
	SUBTREECOM     = 35, // 3D center of mass of subtree
	SUBTREELINVEL  = 36, // 3D linear velocity of subtree
	SUBTREEANGMOM  = 37, // 3D angular momentum of subtree

	// sensors of geometric relationships
	INSIDESITE     = 38, // 1 if object is inside a site, 0 otherwise
	GEOMDIST       = 39, // signed distance between two geoms
	GEOMNORMAL     = 40, // normal direction between two geoms
	GEOMFROMTO     = 41, // segment between two geoms

	// sensors for reporting contacts which occurred during the simulation
	CONTACT        = 42, // contacts which occurred during the simulation

	// global sensors
	E_POTENTIAL    = 43, // potential energy
	E_KINETIC      = 44, // kinetic energy
	CLOCK          = 45, // simulation time

	// sensors related to SDFs
	TACTILE        = 46, // tactile sensor

	// plugin-controlled sensors
	PLUGIN         = 47, // plugin-controlled

	// user-defined sensor
	USER           = 48, // sensor data provided by mjcb_sensor callback
} // type of sensor

tStage :: enum u32 {
	NONE = 0, // no computations
	POS  = 1, // position-dependent computations
	VEL  = 2, // velocity-dependent computations
	ACC  = 3, // acceleration/force-dependent computations
} // computation stage

tDataType :: enum u32 {
	REAL       = 0, // real values, no constraints
	POSITIVE   = 1, // positive values; 0 or negative: inactive
	AXIS       = 2, // 3D unit vector
	QUATERNION = 3, // unit quaternion
} // data type for sensors

tConDataField :: enum u32 {
	CONDATA_FOUND   = 0, // whether a contact was found
	CONDATA_FORCE   = 1, // contact force
	CONDATA_TORQUE  = 2, // contact torque
	CONDATA_DIST    = 3, // contact penetration distance
	CONDATA_POS     = 4, // contact position
	CONDATA_NORMAL  = 5, // contact frame normal
	CONDATA_TANGENT = 6, // contact frame first tangent
	CONDATA_LINVEL  = 7, // contact linear velocity
	CONDATA_ANGVEL  = 8, // contact angular velocity
	NCONDATA        = 9, // number of contact sensor data fields
} // data fields returned by contact sensors

tRayDataField :: enum u32 {
	RAYDATA_DIST   = 0, // distance from ray origin to nearest surface
	RAYDATA_DIR    = 1, // normalized ray direction
	RAYDATA_ORIGIN = 2, // ray origin
	RAYDATA_POINT  = 3, // point at which ray intersects nearest surface
	RAYDATA_NORMAL = 4, // surface normal at intersection point
	RAYDATA_DEPTH  = 5, // depth along z-axis
	NRAYDATA       = 6, // number of rangefinder sensor data fields
} // data fields returned by rangefinder sensors

CamOut_Bit :: enum u32 {
	RGB    = 0, // RGB image
	DEPTH  = 1, // depth image (distance from camera plane)
	DIST   = 2, // distance image (distance from camera origin)
	NORMAL = 3, // normal image
	SEG    = 4, // segmentation image
}

tCamOutBit :: bit_set[CamOut_Bit;u32] // camera output type bitflags

tSameFrame :: enum u8 {
	NONE       = 0, // no alignment
	BODY       = 1, // frame is same as body frame
	INERTIA    = 2, // frame is same as inertial frame
	BODYROT    = 3, // frame orientation is same as body orientation
	INERTIAROT = 4, // frame orientation is same as inertia orientation
} // frame alignment of bodies with their children

tSleepPolicy :: enum u32 {
	AUTO         = 0, // compiler chooses sleep policy
	AUTO_NEVER   = 1, // compiler sleep policy: never
	AUTO_ALLOWED = 2, // compiler sleep policy: allowed
	NEVER        = 3, // user sleep policy: never
	ALLOWED      = 4, // user sleep policy: allowed
	INIT         = 5, // user sleep policy: initialized asleep
} // per-tree sleep policy

tLRMode :: enum u32 {
	NONE       = 0, // do not process any actuators
	MUSCLE     = 1, // process muscle actuators
	MUSCLEUSER = 2, // process muscle and user actuators
	ALL        = 3, // process all actuators
} // mode for actuator length range computation

tFlexSelf :: enum u32 {
	NONE   = 0, // no self-collisions
	NARROW = 1, // skip midphase, go directly to narrowphase
	BVH    = 2, // use BVH in midphase (if midphase enabled)
	SAP    = 3, // use SAP in midphase
	AUTO   = 4, // choose between BVH and SAP automatically
} // mode for flex selfcollide

tFricMix :: enum u32 {
	MAX       = 0, // maximum: max(f1, f2)
	GEOMETRIC = 1, // geometric mean: sqrt(f1 * f2)
	MIN       = 2, // minimum: min(f1, f2)
} // friction mixing rule for contact pairs

tSolMix :: enum u32 {
	AVERAGE = 0, // arithmetic average (legacy default)
	SERIES  = 1, // viscoelastic series compliance (soft dominates)
} // solver parameter mixing rule for contact pairs

tSDFType :: enum u32 {
	SINGLE       = 0, // single SDF
	INTERSECTION = 1, // max(A, B)
	MIDSURFACE   = 2, // A - B
	COLLISION    = 3, // A + B + abs(max(A, B))
} // signed distance function (SDF) type

State_Bit :: enum u32 {
	TIME         = 0,  // time
	QPOS         = 1,  // position
	QVEL         = 2,  // velocity
	ACT          = 3,  // actuator activation
	HISTORY      = 4,  // history buffers (control, sensor)
	WARMSTART    = 5,  // acceleration used for warmstart
	CTRL         = 6,  // control
	QFRC_APPLIED = 7,  // applied generalized force
	XFRC_APPLIED = 8,  // applied Cartesian force/torque
	EQ_ACTIVE    = 9,  // enable/disable constraints
	MOCAP_POS    = 10, // positions of mocap bodies
	MOCAP_QUAT   = 11, // orientations of mocap bodies
	USERDATA     = 12, // user data
	PLUGIN       = 13, // plugin state
	PLASTIC      = 14, // plastic state
}

//---------------------------------- enum types (mjData) -------------------------------------------
tState :: bit_set[State_Bit;u32] // state elements
STATE_PHYSICS :: tState{.QPOS, .QVEL, .ACT, .HISTORY, .PLASTIC}
STATE_FULLPHYSICS :: tState{.TIME, .QPOS, .QVEL, .ACT, .HISTORY, .PLUGIN, .PLASTIC}
STATE_USER :: tState {
	.CTRL,
	.QFRC_APPLIED,
	.XFRC_APPLIED,
	.EQ_ACTIVE,
	.MOCAP_POS,
	.MOCAP_QUAT,
	.USERDATA,
}
STATE_INTEGRATION :: tState {
	.TIME,
	.QPOS,
	.QVEL,
	.ACT,
	.HISTORY,
	.WARMSTART,
	.CTRL,
	.QFRC_APPLIED,
	.XFRC_APPLIED,
	.EQ_ACTIVE,
	.MOCAP_POS,
	.MOCAP_QUAT,
	.USERDATA,
	.PLUGIN,
	.PLASTIC,
}

tConstraint :: enum u32 {
	EQUALITY             = 0, // equality constraint
	FRICTION_DOF         = 1, // dof friction
	FRICTION_TENDON      = 2, // tendon friction
	LIMIT_JOINT          = 3, // joint limit
	LIMIT_TENDON         = 4, // tendon limit
	CONTACT_FRICTIONLESS = 5, // frictionless contact
	CONTACT_PYRAMIDAL    = 6, // frictional contact, pyramidal friction cone
	CONTACT_ELLIPTIC     = 7, // frictional contact, elliptic friction cone
} // type of constraint

tConstraintState :: enum u32 {
	SATISFIED = 0, // constraint satisfied, zero cost (limit, contact)
	QUADRATIC = 1, // quadratic cost (equality, friction, limit, contact)
	LINEARNEG = 2, // linear cost, negative side (friction)
	LINEARPOS = 3, // linear cost, positive side (friction)
	CONE      = 4, // squared distance to cone cost (elliptic contact)
} // constraint state

tWarning :: enum u32 {
	WARN_INERTIA     = 0, // (near) singular inertia matrix
	WARN_CONTACTFULL = 1, // too many contacts in contact list
	WARN_CNSTRFULL   = 2, // too many constraints
	WARN_BADQPOS     = 3, // bad number in qpos
	WARN_BADQVEL     = 4, // bad number in qvel
	WARN_BADQACC     = 5, // bad number in qacc
	WARN_BADCTRL     = 6, // bad number in ctrl
	NWARNING         = 7, // number of warnings
} // warning types

tTimer :: enum u32 {
	// main api
	TIMER_STEP           = 0, // step
	TIMER_FORWARD        = 1, // forward
	TIMER_INVERSE        = 2, // inverse

	// breakdown of step/forward
	TIMER_POSITION       = 3, // fwdPosition
	TIMER_VELOCITY       = 4, // fwdVelocity
	TIMER_ACTUATION      = 5, // fwdActuation
	TIMER_CONSTRAINT     = 6, // fwdConstraint
	TIMER_ADVANCE        = 7, // mj_Euler, mj_implicit

	// breakdown of fwdPosition
	TIMER_POS_KINEMATICS = 8,  // kinematics, com, tendon, transmission
	TIMER_POS_INERTIA    = 9,  // inertia computations
	TIMER_POS_COLLISION  = 10, // collision detection
	TIMER_POS_MAKE       = 11, // make constraints
	TIMER_POS_PROJECT    = 12, // project constraints

	// breakdown of mj_collision
	TIMER_COL_BROAD      = 13, // broadphase
	TIMER_COL_NARROW     = 14, // narrowphase
	NTIMER               = 15, // number of timers
} // internal timers

tSleepState :: enum i32 {
	STATIC = -1, // object is static
	ASLEEP = 0,  // object is asleep
	AWAKE  = 1,  // object is awake
} // sleep state of an object

//---------------------------------- logging -------------------------------------------------------
tLogLevel :: enum u32 {
	DEBUG   = 0, // internal engine debug trace (opt-in via topic filtering)
	INFO    = 1, // informational (opt-in via topic filtering)
	WARNING = 2, // warning
	ERROR   = 3, // error
} // log message severity

tLogTopic :: enum u32 {
	TOPIC_NONE     = 0, // no topic (always passes filtering)

	// INFO topics:
	TOPIC_TIME_STP = 1, // timing diagnostics (step)
	TOPIC_TIME_CMP = 2, // timing diagnostics (compile)

	// DEBUG topics:
	TOPIC_SLEEP    = 3, // sleep/wake events
	NTOPIC         = 3, // number of filterable topics
} // log topic identifiers

LogMessage :: struct {
	level:     tLogLevel, // mjtLogLevel
	topic:     tLogTopic, // mjtLogTopic (0 for error/warning/user)
	subject:   [1024]i8,  // message subject (one-liner, printf-formatted)
	body:      cstring,   // message body (multi-line detail, or NULL)
	func:      cstring,   // __func__ or NULL
	file:      cstring,   // __FILE__ or NULL
	line:      i32,       // __LINE__ or 0
	timestamp: b8,        // prepend timestamp to output
} // structured log message

LogConfig :: struct {
	logto_console: b8,       // print to console (default: true)
	logto_file:    b8,       // print to log file (default: true)
	logfile:       [1024]i8, // log file path (default: "MUJOCO_LOG.TXT")
	topics:        i32,      // enabled info topic bitmask (default: 0)
} // log handler default configuration

// function type for log handler callback; must be thread-safe, must not call mju_error
fLogHandler :: proc "c" (_: ^LogMessage)
