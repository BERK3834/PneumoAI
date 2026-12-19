function put(path,value)
if isstruct(value), value=jsonencode(value,PrettyPrint=true); end
fid=fopen(path,'w','n','UTF-8'); assert(fid>0,'p3:Write','Cannot write: %s',path);
c=onCleanup(@() fclose(fid)); fprintf(fid,'%s\n',char(value));
end
