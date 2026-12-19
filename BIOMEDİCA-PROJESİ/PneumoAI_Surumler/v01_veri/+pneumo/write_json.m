function write_json(path, value)
fid = fopen(path,'w','n','UTF-8');
assert(fid >= 0, 'Pneumo:Write', 'Cannot create JSON file.');
cleanup = onCleanup(@() fclose(fid));
fprintf(fid,'%s\n',jsonencode(value,'PrettyPrint',true));
end
