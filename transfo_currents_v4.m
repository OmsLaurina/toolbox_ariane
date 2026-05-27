% Transform NEMO outputs (U,V,W) into 4D velocity fields for ARIANE-3D

% Output:

%   curr_struc.lon   [nx x 1]
%   curr_struc.lat   [ny x 1]
%   curr_struc.depth [nz x 1]
%   curr_struc.time  [nt x 1]
%   curr_struc.U     [nx x ny x nz x nt]
%   curr_struc.V     [nx x ny x nz x nt]
%   curr_struc.W     [nx x ny x nz x nt]

clear; close all;
disp('--- transfo_currents ---');

% Choose current files name
name_curr = 'NEMO_EMMA';

%% =========================
% Files
%% =========================

% currents_repertory = 'NEMO_historical';
% current_file_U = 'SE_grid_U_1979_2005.nc';
% current_file_V = 'SE_grid_V_1979_2005.nc';
% current_file_W = 'SE_grid_W_1979_2005.nc';
% meshmask_file = 'CPL-piCtl-DGVM_mesh_mask.nc';

currents_repertory = 'Emma';
current_file_U = 'AustralOpen_gridU_3901_4000.nc';
current_file_V = 'AustralOpen_gridV_3901_4000.nc';
current_file_W = 'AustralOpen_gridW_3901_4000.nc';
meshmask_file = 'CPL-AustralOpen-3X-corr_mesh_mask.nc';

file_U = ['ariane_workplace/currents/' currents_repertory '/' current_file_U];
file_V = ['ariane_workplace/currents/' currents_repertory '/' current_file_V];
file_W = ['ariane_workplace/currents/' currents_repertory '/' current_file_W];
meshfile = ['ariane_workplace/currents/' currents_repertory '/' meshmask_file];

% Check size
disp('Size file U :') 
size(ncread(file_U,'nav_lon'))

disp('Size file V :') 
size(ncread(file_V,'nav_lon'))

%% =========================
% Read coordinates
%% =========================

lon2D = double(ncread(file_U,'nav_lon'));      % [nx x ny]
lat2D = double(ncread(file_U,'nav_lat'));
depth = double(ncread(file_U,'depthu'));       % [nz x 1]
time  = double(ncread(file_U,'time_counter')); % [nt x 1]

% Convert time to MATLAB datenum
time = time/86400 + datenum(1900,1,1);

%% =========================
% Subset domain (optional)
%% =========================

USE_SUBSET = false;

if USE_SUBSET
    lon_min = 0; lon_max = 4;
    lat_min = -5; lat_max = 0;
    mask = lon2D>=lon_min & lon2D<=lon_max & lat2D>=lat_min & lat2D<=lat_max;
else
    mask = true(size(lon2D));
end

[ix, iy] = find(mask);
ix = unique(ix); iy = unique(iy);
lon = lon2D(ix, iy);   % [nx x ny]
lat = lat2D(ix, iy);   % [nx x ny]

nx = length(ix); ny = length(iy); nz = length(depth); nt = length(time);

disp(['Domain size: nx=', num2str(nx), ', ny=', num2str(ny), ', nz=', num2str(nz), ', nt=', num2str(nt)]);

%% =========================
% Preallocate velocity arrays
%% =========================

U_all = nan(nx,ny,nz,nt);
V_all = nan(nx,ny,nz,nt);
W_all = nan(nx,ny,nz,nt);

%% =========================
% Read velocity fields
%% =========================

for it = 1:nt

    disp(['Reading time step ', num2str(it),' / ', num2str(nt)]);
    
    u = ncread(file_U,'uo',[ix(1), iy(1), 1, it],[nx, ny, nz, 1]);
    v = ncread(file_V,'vo',[ix(1), iy(1), 1, it],[nx, ny, nz, 1]);
    w = ncread(file_W,'wo',[ix(1), iy(1), 1, it],[nx, ny, nz, 1]);

    u(u>1e19) = NaN;
    v(v>1e19) = NaN;
    w(w>1e19) = NaN;
    
    % Assign
    U_all(:,:,:,it) = u;
    V_all(:,:,:,it) = v;
    W_all(:,:,:,it) = w;

end

%% =========================
% Verification step
%% =========================

disp('--- Verification ---');
disp(['Size U_all: ', mat2str(size(U_all)), ' (expected [nx ny nz nt])']);
disp(['Size V_all: ', mat2str(size(V_all))]);
disp(['Size W_all: ', mat2str(size(W_all))]);

assert(isequal(size(U_all),[nx,ny,nz,nt]), 'Error: U_all size mismatch');
assert(isequal(size(V_all),[nx,ny,nz,nt]), 'Error: V_all size mismatch');
assert(isequal(size(W_all),[nx,ny,nz,nt]), 'Error: W_all size mismatch');

%% =========================
% Build output structure
%% =========================

curr_struc = struct();
curr_struc.lon   = lon;
curr_struc.lat   = lat;
curr_struc.depth = depth;
curr_struc.time  = time;
curr_struc.U     = U_all;
curr_struc.V     = V_all;
curr_struc.W     = W_all;

save('ariane_workplace/outputs/curr_struc_3D.mat','curr_struc','-v7.3');

%% =========================
% Call write_ariane_currents
%% =========================

disp('Writing Ariane currents & meshmask...');

write_ariane_currents_v4(curr_struc, name_curr, meshfile);

%% =========================
% Plot check
%% =========================

Utest = curr_struc.U(:,:,1,1);
Vtest = curr_struc.V(:,:,1,1);
figure;
quiver(curr_struc.lon, curr_struc.lat, Utest, Vtest);
axis equal;
title('Check U/V vectors first level');

it = 1;
ix = round(size(curr_struc.lon,1)/2);
Wsec = squeeze(curr_struc.W(ix,:,:,it));
figure;
pcolor(curr_struc.lat(ix,:), -curr_struc.depth, Wsec');
shading flat;
colorbar;
xlabel('Latitude');
ylabel('Depth (m)');
title('Vertical section of W');

disp('--- transfo_currents : DONE ---');