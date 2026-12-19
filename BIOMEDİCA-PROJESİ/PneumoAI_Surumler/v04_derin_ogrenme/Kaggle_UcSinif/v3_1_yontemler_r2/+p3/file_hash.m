function h=file_hash(path)
fid=fopen(path,'rb'); assert(fid>0,'p3:Read','Cannot read file.'); c=onCleanup(@() fclose(fid));
md=java.security.MessageDigest.getInstance('SHA-256');
while ~feof(fid), bytes=fread(fid,1024^2,'*uint8'); md.update(bytes); end
d=typecast(md.digest(),'uint8'); h=string(lower(reshape(dec2hex(d,2).',1,[])));
end
