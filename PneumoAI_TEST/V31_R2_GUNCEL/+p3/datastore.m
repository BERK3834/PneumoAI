function ds=datastore(paths,labels,classes)
y=categorical(string(labels),classes,classes);
assert(isequal(string(categories(y))',classes),'p3:ClassOrder','Category order changed.');
ds=imageDatastore(cellstr(paths),'Labels',y,'ReadFcn',@p3.read_png);
end
