uniform sampler2D gtexture;
in vec2 uv;
/* RENDERTARGETS: 0 */
void main() {
#ifndef SOLID
    if (texture(gtexture,uv).a < 0.50) discard;
#endif
    gl_FragData[0] = vec4(1.0);
}
