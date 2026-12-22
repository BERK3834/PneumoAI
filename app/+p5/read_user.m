function [gray,rgb,decoder]=read_user(path)
fid=fopen(path,'rb');assert(fid>=0,'p5:Read','Cannot open file');clean=onCleanup(@()fclose(fid));b=fread(fid,12,'*uint8')';clear clean
assert(numel(b)>=4,'p5:Read','Empty or invalid image');fmt='';decoder='MATLAB';
if isequal(b(1:3),uint8([255 216 255])),fmt='jpg';elseif isequal(b(1:4),uint8([137 80 78 71])),fmt='png';elseif isequal(b(1:4),uint8([73 73 42 0]))||isequal(b(1:4),uint8([77 77 0 42])),fmt='tif';elseif isequal(b(1:2),uint8('BM')),fmt='bmp';elseif isequal(b(1:4),uint8('GIF8')),fmt='gif';elseif numel(b)>=12&&isequal(b(1:4),uint8('RIFF'))&&isequal(b(9:12),uint8('WEBP')),fmt='webp';end
assert(~isempty(fmt),'p5:Read','Unsupported image signature');map=[];
if strcmp(fmt,'webp')
 native=false;formats=imformats;for k=1:numel(formats),native=native||any(strcmpi(formats(k).ext,'webp'));end
 if native,[a,map]=imread(path,'webp');else
  tmp=[tempname '.png'];cleanup=onCleanup(@()deleteIfExists(tmp));done=false;
  try,mod=py.importlib.import_module('PIL.Image');im=mod.open(char(path));im=im.convert('RGB');im.save(tmp);im.close();done=true;decoder='Python/Pillow';catch,end
  assert(done,'p5:WebP','WebP requires a configured Python environment with Pillow. Configure pyenv and install Pillow.');
  a=imread(tmp);clear cleanup
 end
else
 info=imfinfo(path,fmt);assert(isscalar(info),'p5:Frames','Multi-frame image unsupported');[a,map]=imread(path,fmt);
end
if ~isempty(map),a=im2uint8(ind2rgb(a,map));end
if ndims(a)==3&&size(a,3)==4,a=a(:,:,1:3);end
assert(isa(a,'uint8')||isa(a,'uint16'),'p5:Type','Unsupported pixel type');
if ismatrix(a),rgb=repmat(a,1,1,3);elseif size(a,3)==3,rgb=a;else,error('p5:Channels','Invalid channels');end
gray=im2single(rgb2gray(rgb));
end
function deleteIfExists(p)
if isfile(p),delete(p);end
end
