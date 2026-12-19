function out=new_output(path,sources)
out=p3.canon(path);
for item=string(sources(:))'
    source=p3.canon(item);
    assert(~strcmpi(out,source) && ~startsWith(lower(out),lower(source)+filesep) && ...
        ~startsWith(lower(source),lower(out)+filesep),'p3:UnsafeOutput','Output must be separate from data/code.');
end
assert(~isfolder(out) && ~isfile(out),'p3:Exists','Use a NEW output folder.');
end
