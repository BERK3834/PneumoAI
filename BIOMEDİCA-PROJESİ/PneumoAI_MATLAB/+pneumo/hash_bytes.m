function h = hash_bytes(bytes)
% SHA-256 through the JVM bundled with MATLAB; no external dependency.
md = java.security.MessageDigest.getInstance('SHA-256');
md.update(typecast(uint8(bytes(:)), 'int8'));
digest = typecast(md.digest(), 'uint8');
h = string(lower(reshape(dec2hex(digest,2).',1,[])));
end
