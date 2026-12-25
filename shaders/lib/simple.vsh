out vec4 tint;
out vec2 uv;
out vec2 lm;
out vec3 playerPos;
uniform mat4 gbufferModelViewInverse;
void main() {
    gl_Position = ftransform();
    tint = gl_Color;
    uv = (gl_TextureMatrix[0]*gl_MultiTexCoord0).xy;
    lm = (gl_TextureMatrix[1]*gl_MultiTexCoord1).xy;
    playerPos = (gbufferModelViewInverse*(gl_ModelViewMatrix*gl_Vertex)).xyz;
}
