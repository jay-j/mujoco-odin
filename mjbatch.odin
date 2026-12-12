// Copyright 2026 DeepMind Technologies Limited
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

Batch :: struct {}

// function run on one simulation by mjb_apply
fBatchFunc :: proc "c" (m: ^Model, d: ^Data, sim: i32, arg: rawptr)

BatchConfig :: struct {
	nthread:    i32, // threads including the caller's; <= 0: one per logical CPU
	persistent: b8,  // one mjData per simulation instead of one per thread
} // parameters of mjb_makeBatch

BatchRecord :: struct {
	field: cstring, // mjData field (as for mjb_output), NULL: record a state
	spec:  tState,  // mjtState bits of the recorded state
	buf:   rawptr,  // output (n x nstep x size), of the field's type
} // mjData field or state recorded by mjb_rollout


when ODIN_OS == .Windows {
	foreign import lib "mujoco.dll"
} else when ODIN_OS == .Darwin {
	foreign import lib "libmujoco.4.1.0.dylib"
} else {
	foreign import lib "libmujoco.so.4.1.0"
}
@(default_calling_convention = "c", link_prefix = "mj")
foreign lib {
	// Set default batch parameters: one thread per logical CPU, one mjData per thread.
	b_defaultConfig :: proc(config: ^BatchConfig) ---

	// Allocate a batch of nsim simulations of a copy of m; return NULL and write error on failure.
	// Nullable: config, error
	b_makeBatch :: proc(m: ^Model, nsim: i32, config: ^BatchConfig, error: cstring, error_sz: i32) -> ^Batch ---

	// Free a batch.
	b_deleteBatch :: proc(b: ^Batch) ---

	// Return size of a state row: mj_stateSize(m, mjSTATE_INTEGRATION).
	b_nstate :: proc(b: ^Batch) -> i32 ---

	// Return state rows (nsim x nstate), in mj_getState order.
	b_state :: proc(b: ^Batch) -> ^f64 ---

	// Return address of a state component (one mjtState bit) in the first row; rows are nstate apart.
	// Nullable: size
	b_stateComponent :: proc(b: ^Batch, component: tState, size: ^i32) -> ^f64 ---

	// Return warning counters (nsim x mjNWARNING).
	b_warning :: proc(b: ^Batch) -> ^WarningStat ---

	// Advance simulations by nstep calls to mj_step, then compute stages up to stage (mjtStage);
	// return number of failed simulations.
	// Nullable: ids
	b_step :: proc(b: ^Batch, ids: ^i32, nid: i32, nstep: i32, stage: tStage) -> i32 ---

	// Compute stages up to stage (mjtStage) on simulations; return number of failed simulations.
	// Nullable: ids
	b_forward :: proc(b: ^Batch, ids: ^i32, nid: i32, stage: tStage) -> i32 ---

	// Reset simulations to keyframes (key, per simulation; -1 or NULL: defaults), then compute stages;
	// return number failed.
	// Nullable: ids, key
	b_reset :: proc(b: ^Batch, ids: ^i32, nid: i32, key: ^i32, stage: i32) -> i32 ---

	// Return status of each simulation's last call (nsim): nonzero if it raised an error.
	b_status :: proc(b: ^Batch) -> ^i32 ---

	// Return error message of simulation's last call, or "" if none.
	b_error :: proc(b: ^Batch, sim: i32) -> cstring ---

	// Copy mjData field out after every call; return its storage (nsim x size), NULL if invalid.
	// Nullable: size, elemsize
	b_output :: proc(b: ^Batch, name: cstring, size: ^i32, elemsize: ^i32) -> rawptr ---

	// Give mjModel field per-simulation values; return its storage (nsim x size), NULL if invalid.
	// Nullable: size, elemsize
	b_expand :: proc(b: ^Batch, name: cstring, size: ^i32, elemsize: ^i32) -> rawptr ---

	// Return storage (nsim x size) of mjModel field if expanded, without expanding it; NULL if not.
	// Nullable: size, elemsize
	b_expanded :: proc(b: ^Batch, name: cstring, size: ^i32, elemsize: ^i32) -> rawptr ---

	// Run mj_setConst on each simulation's model; return number of failed simulations.
	// Nullable: ids
	b_setConst :: proc(b: ^Batch, ids: ^i32, nid: i32) -> i32 ---

	// Run simulation i on models[i], the caller's, instead of the batch's model; NULL: the batch's.
	// Nullable: models
	b_setModels :: proc(b: ^Batch, models: ^^Model) ---

	// Advance simulations with per-substep controls and records; return number failed.
	// Nullable: ids, control, record
	b_rollout :: proc(b: ^Batch, ids: ^i32, nid: i32, nstep: i32, control: ^f64, control_spec: i32, record: ^BatchRecord, nrecord: i32) -> i32 ---

	// Run func on each simulation, saving the state if save is nonzero; return number failed.
	// Nullable: ids, arg
	b_apply :: proc(b: ^Batch, ids: ^i32, nid: i32, func: fBatchFunc, arg: rawptr, save: i32) -> i32 ---

	// Write simulation sim's model into m, which has the batch's sizes, such as a copy of mjb_model.
	b_getModel :: proc(b: ^Batch, sim: i32, m: ^Model) ---

	// Write simulation sim's state into d, which has the batch's sizes; persistent: its whole mjData.
	b_getData :: proc(b: ^Batch, sim: i32, d: ^Data) ---

	// Return number of simulations.
	b_nsim :: proc(b: ^Batch) -> i32 ---

	// Return number of threads, including the caller's.
	b_nthread :: proc(b: ^Batch) -> i32 ---

	// Return 1 if the batch keeps one mjData per simulation, 0 otherwise.
	b_persistent :: proc(b: ^Batch) -> i32 ---

	// Return the batch's copy of the model.
	b_model :: proc(b: ^Batch) -> ^Model ---
}
