// sdx_version.h -- which SuperDex a rig is built against.
// SuperDex v1.1.0 (1 December 2026) removed the experimental friction-model switch (CoulombFrictionModel), moved
// rods out of the experimental API (RodActorParams, Scene::CreateRodActor) and made contact and joint friction
// elasto-plastic by default. Its header mochi_core/articulated_body/joint_friction.h is new in v1.1.0, so its presence
// tells the two apart. Built against v1.0.0 (the commit in UPSTREAM_COMMIT) SDX_V110 is 0 and every rig compiles the
// lines it compiled before.
#pragma once
#if __has_include(<mochi_core/articulated_body/joint_friction.h>)
#define SDX_V110 1
#else
#define SDX_V110 0
#endif
