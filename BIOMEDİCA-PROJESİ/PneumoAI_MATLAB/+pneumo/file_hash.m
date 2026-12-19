function h = file_hash(path)
fid = fopen(path,'rb');
assert(fid >= 0, 'Pneumo:Read', 'Cannot open source file.');
cleanup = onCleanup(@() fclose(fid));
h = pneumo.hash_bytes(fread(fid,Inf,'*uint8'));
end
