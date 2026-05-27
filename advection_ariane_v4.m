% Write initial position file, namelist and run ARIANE-3D

function positions = advection_ariane_v4(pos_ini, name_curr, varargin)

% Inputs:

%    pos_ini           : Initial positions [col: lon,lat,depth; row: npart]  
%    name_curr         : File name
%    varargin          : dt, time0, nb_advec, forback

% Outputs :

%    positions         : Structures of positions
%    ariane outputs

% Default varargin
[arg, flag] = read_varargin(varargin, ...
    {'dt',0.1,'time0',12,'nb_advec',12}, {'backward'});

% Output directory
dir_ariane_global = 'ariane_workplace/outputs/';

%% =========================
% CHECKING INPUTS
%% =========================

if isempty(pos_ini)
    positions = struct('lon2D',[],'lat2D',[],'depth3D',[], ...
                       'time',[],'lon_ini',[],'lat_ini',[], ...
                       'depth_ini',[]);
   return
end

%% =========================
% LOADING MESHMASK AND CURRENTS
%% =========================

% Meshmask
meshmask_file = fullfile(dir_ariane_global, ['meshmask_',name_curr,'.nc']);

% Currents
list_curr = dir(fullfile(dir_ariane_global, [name_curr,'*_0*.nc']));

if isempty(list_curr)
    error('No current files found for Ariane.');
end

%% =========================
% TIME INFORMATIONS
%% =========================

% Time serie
nfiles = numel(list_curr);
time_curr = NaN(nfiles,1); 

for i = 1:nfiles
    tmp = ncread(fullfile(dir_ariane_global,list_curr(i).name),'time');
    time_curr(i) = tmp;
end

disp('Time curr:')
disp(time_curr)

if any(isnan(time_curr))
    error('Time variable missing in current files.');
end

% Temporal resolution
dtcurr = mean(diff(time_curr)); 
disp('dtcurr :')
disp(dtcurr)

% Time window (between 1 and nfiles)
time0_idx = max(min(arg.time0, nfiles),1);
disp('time0_idx:')
disp(time0_idx)

% Time direction
nb_files  = min(arg.nb_advec, nfiles);
if flag.backward
    itime_curr = [max(time0_idx-nb_files+1,1), time0_idx];
else
    itime_curr = [time0_idx, min(time0_idx+nb_files-1,nfiles)];
end

disp('itime_curr :')
disp(itime_curr)

%% =========================
% WRITING NAMELIST
%% =========================

write_ariane_namelist_v4(name_curr, ...
    'dt', arg.dt, ...
    'nb_advec', nb_files, ...
    'dtcurr', dtcurr, ...
    'itime_curr', itime_curr, ...
    varargin{:});

%% =========================
% WRITING INITIAL POSITIONS
%% =========================

% Convert geographical positions to index for Ariane
pos_ini_ijk = geo2index_v4(pos_ini,meshmask_file);

% Avoid particles on grid boundaries
mask = round(pos_ini_ijk) == pos_ini_ijk;
pos_ini_ijk = pos_ini_ijk + mask*1e-3;

% Delete invalid positions
iok = ~any(isnan(pos_ini_ijk),2);
 
% Time index at time0
it0 = time0_idx - itime_curr(1) + 1;
disp('it0')
disp(it0)

% Write file
mat = [pos_ini_ijk(iok,:), repmat([it0 1],sum(iok),1)];
fid = fopen(fullfile(dir_ariane_global,'initial_positions.txt'),'w');
fprintf(fid,'%.3f %.3f %.3f %.3f %.3f\n',mat');
fclose(fid);

disp('Initial position file written!');

%% =========================
% RUN ARIANE
%% =========================

ariane_exec = '~/Bureau/ariane-v2.4.0_06/src/ariane/ariane';

cmd = sprintf('cd %s; %s > ariane_output.txt', dir_ariane_global,ariane_exec);
status = unix(cmd);

if status ~= 0
    error('Ariane execution failed.');
end

disp('Trajectories calculated!');

%% =========================
% LOADING RESULTS
%% =========================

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
        positions.depth2D = positions.depth3D(:,idx);
    end
end

end