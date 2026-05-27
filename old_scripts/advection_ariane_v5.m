function positions = advection_ariane_v5(pos_ini, name_curr, varargin)
%% ADVECTION_ARIANE_V5

dir_ariane_global = 'ariane_workplace/outputs/';

[arg, flag] = read_varargin(varargin, ...
    {'dt',0.1,'time0',12,'nb_advec',12}, {'backward'});

%% -------------------- Check input -------------------- %%

if isempty(pos_ini)
    positions = struct('lon2D',[],'lat2D',[],'depth3D',[], ...
                       'time',[],'lon_ini',[],'lat_ini',[], ...
                       'depth_ini',[]);
   return
end

%% -------------------- Load mesh -------------------- %%

ncfile = fullfile(dir_ariane_global, ['meshmask_',name_curr,'.nc']);

lonU = double(ncread(ncfile,'xu'));
latV = double(ncread(ncfile,'yv'));
zw   = double(ncread(ncfile,'zw'));

tmask   = double(ncread(ncfile,'tmask'));
tmask2   = double(ncread(ncfile,'tmask2'));

fprintf('lat min/max model: %.2f %.2f\n', min(latV(:)), max(latV(:)))
fprintf('lon min/max init: %.2f %.2f\n', min(pos_ini(:,1)), max(pos_ini(:,1)))

shift_lon_factor = 0;
if min(lonU(:)) > max(pos_ini(:,1))
    shift_lon_factor = 360;
elseif max(lonU(:)) < min(pos_ini(:,1))
    shift_lon_factor = -360;
end

%% -------------------- Get current files -------------------- %%

list_curr = dir(fullfile(dir_ariane_global, [name_curr,'*_0*.nc']));

if isempty(list_curr)
    error('No current files found for Ariane.');
end

nfiles = numel(list_curr);
time_curr = NaN(nfiles,1);

for i = 1:nfiles
    tmp = ncread(fullfile(dir_ariane_global,list_curr(i).name),'time');
    time_curr(i) = tmp;
end

disp('Time curr')
disp(time_curr)

if any(isnan(time_curr))
    error('Time variable missing in current files.');
end

dtcurr = mean(diff(time_curr));
disp('dtcurr :')
disp(dtcurr)


%% -------------------- Time window -------------------- %%

time0_idx = max(min(arg.time0, nfiles),1);
disp('time0_idx :')
disp(time0_idx)
nb_files  = min(arg.nb_advec, nfiles);

if flag.backward
    itime_curr = [max(time0_idx-nb_files+1,1), time0_idx];
else
    itime_curr = [time0_idx, min(time0_idx+nb_files-1,nfiles)];
end

disp('itime_curr :')
disp(itime_curr)

%% -------------------- Write namelist -------------------- %%

write_ariane_namelist_v4(name_curr, ...
    'dt', arg.dt, ...
    'nb_advec', nb_files, ...
    'dtcurr', dtcurr, ...
    'itime_curr', itime_curr, ...
    varargin{:});

%% -------------------- Generate particles directly on NEMO grid -------------------- %%

% number of particles per ocean cell
nppcell = 1;

% vertical level(s) where particles are released
k_release = 2; % 1:size(tmask,3);

% optional subsampling in horizontal
istep = 2;
jstep = 2;

pos_ini_xyz = [];

for k = k_release

    maskk = squeeze(tmask(:,:,k));

    % ocean cells only
    [I,J] = find(maskk > 0.5);

    % optional subsampling
    I = I(1:istep:end);
    J = J(1:jstep:end);

    np = length(I);

    % --- generate particles inside each cell ---
    for ip = 1:np

        ii = I(ip);
        jj = J(ip);

        for n = 1:nppcell

            % random subgrid position inside cell
            rx = rand - 0.5;
            ry = rand - 0.5;
            rz = rand - 0.5;

            xpos = ii + 0.5 + 0.4*rx;
            ypos = jj + 0.5 + 0.4*ry;
            zpos = k  + 0.5 + 0.4*rz;

            if tmask(ii,jj,k) < 0.5
                continue
            end

            pos_ini_xyz(end+1,:) = [xpos ypos zpos];

        end
    end
end

disp(['Number of particles generated: ',num2str(size(pos_ini_xyz,1))])

%% -------------------- Write initial file -------------------- %%

mask = round(pos_ini_xyz) == pos_ini_xyz;
pos_ini_xyz = pos_ini_xyz + mask*1e-3;
iok = ~any(isnan(pos_ini_xyz),2);

it0 =  time0_idx - itime_curr(1) + 1;
disp('it0')
disp(it0)

mat = [pos_ini_xyz(iok,:), repmat([it0 1],sum(iok),1)];

fid = fopen(fullfile(dir_ariane_global,'initial_positions.txt'),'w');
fprintf(fid,'%.3f %.3f %.3f %.3f %.3f\n',mat');
fclose(fid);

disp('Initial position file written!');


%% -------------------- Run Ariane -------------------- %%

ariane_exec = '/home/loms/Documents/ariane-v2.4.0_06/src/ariane/ariane';

cmd = sprintf('cd %s; %s > ariane_output.txt',dir_ariane_global,ariane_exec);
status = unix(cmd);

if status ~= 0
    error('Ariane execution failed.');
end

disp('Trajectories calculated!');

%% -------------------- Load results -------------------- %%

ncfile_traj = fullfile(dir_ariane_global,'ariane_trajectories_qualitative.nc');

if ~isfile(ncfile_traj)
    error('Ariane output file missing.');
end

traj_lon = ncread(ncfile_traj,'traj_lon');
traj_lat = ncread(ncfile_traj,'traj_lat');

vars = {ncinfo(ncfile_traj).Variables.Name};
has_depth = any(strcmp(vars,'traj_depth'));

if has_depth
    traj_depth = ncread(ncfile_traj,'traj_depth');
end

%% -------------------- TIME READ -------------------- %%
try
    time_all = ncread(ncfile_traj,'traj_time');
catch
    error('traj_time missing in Ariane output');
end

if isempty(time_all)
    error('Ariane produced empty trajectories (time_all is empty).');
end

time_all = squeeze(time_all);

if size(time_all,1) > 1
    time_all = time_all(1,:);
end

time_all = time_all(:);

mv = ncreadatt(ncfile_traj,'traj_time','missing_value');
time_all(time_all == mv) = NaN;

if all(isnan(time_all))
    error('All trajectory times are NaN → Ariane failed or wrong configuration.');
end

%% -------------------- Expected time -------------------- %%

time_expected = (0:arg.dt:arg.nb_advec)';

%% -------------------- Build output -------------------- %%

np = size(traj_lon,1);
nt = length(time_expected);

positions.lon2D   = traj_lon;
positions.lat2D   = traj_lat;
if has_depth
    positions.depth3D = traj_depth;
else
    positions.depth3D = NaN(size(traj_lon));
end

positions.time    = time_expected + arg.time0;
positions.lon_ini = pos_ini(:,1);
positions.lat_ini = pos_ini(:,2);
positions.depth_ini = pos_ini(:,3);

%% -------------------- Missing values -------------------- %%

mv_lon = ncreadatt(ncfile_traj,'traj_lon','missing_value');
mv_lat = ncreadatt(ncfile_traj,'traj_lat','missing_value');

positions.lon2D(positions.lon2D == mv_lon) = NaN;
positions.lat2D(positions.lat2D == mv_lat) = NaN;

if has_depth
    mv_dep = ncreadatt(ncfile_traj,'traj_depth','missing_value');
    positions.depth3D(positions.depth3D == mv_dep) = NaN;
end

%% -------------------- Reorder backward -------------------- %%

if flag.backward
    [~,idx] = sort(positions.time);
    positions.time = positions.time(idx);
    positions.lon2D = positions.lon2D(:,idx);
    positions.lat2D = positions.lat2D(:,idx);
    if has_depth
        positions.depth3D = positions.depth3D(:,idx);
    end
end

end