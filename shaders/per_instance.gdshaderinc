// Per-instance parameters. The Compatibility renderer (Web) has room for only a few
// hundred instances with instance uniforms, so there every instance gets its own
// material instead (see Fx.set_param).
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
#define PER_INSTANCE uniform
#else
#define PER_INSTANCE instance uniform
#endif
