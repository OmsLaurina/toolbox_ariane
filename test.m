% Set up your simulaitons and run Ariane pipeline

clear; clc; close all;

name_curr = 'NEMO';

dx_init = 0.5;

% min_lon = -170; max_lon = 170;
% min_lat = -80; max_lat = 80;

min_lon = -100; max_lon = 100;
min_lat = -50; max_lat = 50;

% min_lon = -180; max_lon = 180;
% min_lat = -90; max_lat = -20;

dt = 0.1;

nb_timeadvect = 12;

backfor = 'backward';

time0 = 12;

%% -------------------- Load vertical levels -------------------- %%

filename = sprintf('meshmask_%s.nc', name_curr);
zt  = double(ncread(filename,'zt'));

%% -------------------- Initial grid -------------------- %%

[xg, yg] = meshgrid(min_lon:dx_init:max_lon, ...
                    min_lat:dx_init:max_lat);

%initialisation sur une profondeur
iz = 20;

%initialisation sur plusieurs profondeur
% iz_sel = find(zt >= zw(3) & zt <= zw(5)); 
% z_levels = zt(iz_sel);
% pos_ini = [];
% for iz = 1:length(z_levels)
%     pos_ini = [pos_ini; [pos_ini_xy, repmat(z_levels(iz), size(pos_ini_xy,1),1)]];
% end

pos_xyz = [xg(:), yg(:), repmat(zt(iz), numel(xg), 1)];

%% -------------------- Call function -------------------- %%

positions = advection_ariane_v4(pos_xyz, name_curr,'dt', dt, 'time0', time0, 'nbdays_advec', nb_timeadvect, backfor);
save('ariane_workplace/outputs/positions.mat','positions','-v7.3');

%% -------------------- Visual check -------------------- %%

figure;
scatter(pos_xyz(:,1), pos_xyz(:,2), 5, 'filled');
axis equal
title('Initial oceanic positions (filtered by tmask)');
xlabel('lon'); ylabel('lat');

% lon = double(ncread(filename,'xu'));
% lat = double(ncread(filename,'yv'));
% tmask = double(ncread(filename,'tmask'));  % [x y z]
% 
% figure;
% imagesc(lon(:,1), lat(1,:), squeeze(tmask(:,:,1))');
% axis xy; hold on;
% scatter(pos_xyz(:,1), pos_xyz(:,2), 5, 'r', 'filled');