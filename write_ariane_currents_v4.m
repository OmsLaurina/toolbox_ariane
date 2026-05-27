% Write currents and meshmask for ARIANE-3D

function write_ariane_currents_v4(curr, name_curr, meshfile)

% Inputs:

%    curr                  : structure (U,V,W,lon,lat,depth,time)
%    name_curr             : file name
%    meshfile              : meshmask file

% Outputs :

%    name_curr*.nc         : current files
%    name_curr_meshmask.nc : meshmask

if nargin < 3
    error('Need curr, name_curr, meshfile');
end

% Output directory
out_dir = 'ariane_workplace/outputs';
if ~exist(out_dir,'dir'); mkdir(out_dir); end

% Clean old files
old_files = dir(fullfile(out_dir,[name_curr,'_*.nc']));
for i = 1:length(old_files)
    delete(fullfile(out_dir,old_files(i).name));
end

meshmask_file = fullfile(out_dir,['meshmask_',name_curr,'.nc']);
if exist(meshmask_file,'file')
    delete(meshmask_file);
end

fclose('all');

%% =========================
% READING MESH
%% =========================

disp('Reading meshmask...');

% Cell center positions
xt = double(ncread(meshfile,'nav_lon'));
yt = double(ncread(meshfile,'nav_lat'));
zt = ncread(meshfile,'gdept_1d'); zt = squeeze(zt);

% Cell face positions
xu = ncread(meshfile,'glamu'); xu = squeeze(xu);
yu = ncread(meshfile,'gphiu'); yu = squeeze(yu);
xv = ncread(meshfile,'glamv'); xv = squeeze(xv);
yv = ncread(meshfile,'gphiv'); yv = squeeze(yv);
zw0 = ncread(meshfile,'gdepw_0'); zw0 = squeeze(zw0);
zw = ncread(meshfile,'gdepw_1d'); zw = squeeze(zw);

% Scale factors (center:t; face:u/v)
e1t = ncread(meshfile,'e1t'); e1t = squeeze(e1t);
e2t = ncread(meshfile,'e2t'); e2t = squeeze(e2t);
e3t = ncread(meshfile,'e3t_1d'); e3t = squeeze(e3t); % épaisseurs des couches

e1u = ncread(meshfile,'e1u'); e1u = squeeze(e1u);
e2u = ncread(meshfile,'e2u'); e2u = squeeze(e2u);
e1v = ncread(meshfile,'e1v'); e1v = squeeze(e1v);
e2v = ncread(meshfile,'e2v'); e2v = squeeze(e2v);

% Mask
umask = squeeze(ncread(meshfile,'umask'));
vmask = squeeze(ncread(meshfile,'vmask'));
tmask = squeeze(ncread(meshfile,'tmask'));
tmask2 = tmask;
tmask(:) = 1; % Put all at 1 to avoid initial positions errors with Ariane

%% =========================
% WRITING CURRENTS (one file per timestep)
%% =========================

disp('Writing current files...');

U = curr.U;
V = curr.V;
W = curr.W;

[nx,ny,nz,nt] = size(curr.U);
disp('Size U :')
size(curr.U)

for it = 1:nt

    fname = fullfile(out_dir, sprintf('%s_%06d.nc',name_curr,it));

    % Time step extraction
    utmp = U(:,:,:,it);
    vtmp = V(:,:,:,it);
    wtmp = W(:,:,:,it);

    % Replace NaN by 0
    utmp(isnan(utmp)) = 0;
    vtmp(isnan(vtmp)) = 0;
    wtmp(isnan(wtmp)) = 0;

    % Mask
    utmp(umask==0) = 0;
    vtmp(vmask==0) = 0;
    wtmp(tmask==0) = 0;

    nccreate(fname,'u','Dimensions',{'imt',nx,'jmt',ny,'kmt',nz,'lmt',1});
    nccreate(fname,'v','Dimensions',{'imt',nx,'jmt',ny,'kmt',nz,'lmt',1});
    nccreate(fname,'w','Dimensions',{'imt',nx,'jmt',ny,'kmt',nz,'lmt',1});
    nccreate(fname,'time','Dimensions',{'lmt',1});

    ncwrite(fname,'u',utmp);
    ncwrite(fname,'v',vtmp);
    ncwrite(fname,'w',wtmp);
    ncwrite(fname,'time',curr.time(it));

end

disp('Currents written.');

%% =========================
% WRITING MESHMASK
%% =========================

disp('Writing meshmask...');

mesh_out = fullfile(out_dir,['meshmask_',name_curr,'.nc']);

nccreate(mesh_out,'xt','Dimensions',{'imt',nx,'jmt',ny});
nccreate(mesh_out,'yt','Dimensions',{'imt',nx,'jmt',ny});
nccreate(mesh_out,'xu','Dimensions',{'imt',nx,'jmt',ny});
nccreate(mesh_out,'yu','Dimensions',{'imt',nx,'jmt',ny});
nccreate(mesh_out,'xv','Dimensions',{'imt',nx,'jmt',ny});
nccreate(mesh_out,'yv','Dimensions',{'imt',nx,'jmt',ny});

nccreate(mesh_out,'e1t','Dimensions',{'imt',nx,'jmt',ny});
nccreate(mesh_out,'e2t','Dimensions',{'imt',nx,'jmt',ny});
nccreate(mesh_out,'e1u','Dimensions',{'imt',nx,'jmt',ny});
nccreate(mesh_out,'e2u','Dimensions',{'imt',nx,'jmt',ny});
nccreate(mesh_out,'e1v','Dimensions',{'imt',nx,'jmt',ny});
nccreate(mesh_out,'e2v','Dimensions',{'imt',nx,'jmt',ny});

nccreate(mesh_out,'zt','Dimensions',{'kmt',nz});
nccreate(mesh_out,'zw0','Dimensions',{'imt',nx ,'jmt',ny,'kmt',nz});
nccreate(mesh_out,'zw','Dimensions',{'kmt',nz});
nccreate(mesh_out,'e3t','Dimensions',{'kmt',nz});

nccreate(mesh_out,'tmask','Dimensions',{'imt',nx ,'jmt',ny,'kmt',nz});
nccreate(mesh_out,'tmask2','Dimensions',{'imt',nx ,'jmt',ny,'kmt',nz});

ncwrite(mesh_out,'xt', xt);
ncwrite(mesh_out,'yt', yt);
ncwrite(mesh_out,'xu', xu);
ncwrite(mesh_out,'yu', yu);
ncwrite(mesh_out,'xv', xv);
ncwrite(mesh_out,'yv', yv);

ncwrite(mesh_out,'e1t',e1t);
ncwrite(mesh_out,'e2t',e2t);
ncwrite(mesh_out,'e1u',e1u);
ncwrite(mesh_out,'e2u',e2u);
ncwrite(mesh_out,'e1v',e1v);
ncwrite(mesh_out,'e2v',e2v);

ncwrite(mesh_out,'zt',zt);
ncwrite(mesh_out,'zw0',zw0);
ncwrite(mesh_out,'zw',zw);
ncwrite(mesh_out,'e3t',e3t);

ncwrite(mesh_out,'tmask',tmask);
ncwrite(mesh_out,'tmask2',tmask2);

disp('Size tmask :')
size(tmask)

disp('Meshmask written.');

end