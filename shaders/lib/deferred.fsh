uniform sampler2D colortex0;
/* RENDERTARGETS: 4 */
void main() {
    gl_FragData[0] = texelFetch(colortex0,ivec2(gl_FragCoord.xy),0);
}
