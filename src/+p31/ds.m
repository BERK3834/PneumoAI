function ds=ds(T,method,classes)
ds=imageDatastore(cellstr(T.Path),'Labels',categorical(T.Class,classes,classes),'ReadFcn',@(p)p31.input(p,method,T.PixelHash(T.Path==string(p))));
end
