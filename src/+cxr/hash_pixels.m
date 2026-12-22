function h = hash_pixels(rgb)
md = java.security.MessageDigest.getInstance('SHA-256');
header = sprintf('%s:%d:%d:%d:',class(rgb),size(rgb,1),size(rgb,2),size(rgb,3));
md.update(uint8(header));
md.update(typecast(rgb(:),'uint8'));
d = typecast(md.digest(),'uint8');
h = string(lower(reshape(dec2hex(d,2).',1,[])));
end
