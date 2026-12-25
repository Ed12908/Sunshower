// Compress distant shadow texels. Both caster and receiver use this same mapping.
vec3 shadowWarp(vec3 p) {
    p.xy /= 0.42+0.58*length(p.xy);
    return p;
}
