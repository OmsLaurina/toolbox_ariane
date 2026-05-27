
load('ariane_workplace/outputs/positions.mat')

min_lon = -150; max_lon = 150;
min_lat = -90; max_lat = -60;


[xg, yg] = meshgrid(min_lon:dx_init:max_lon, min_lat:dx_init:max_lat);
pos_ini_xy = [xg(:), yg(:)];

dtraj = 0;
fig = figure('Visible','off');
% m_proj('miller', 'lon', [min_lon-dtraj max_lon+dtraj], 'lat', [min_lat-dtraj max_lat+dtraj]); 
% m_coast('patch',[0.8 0.8 0.8],'edgecolor','k');   
% m_grid('box','fancy','tickdir','out');

hold on

npart = size(positions.lon2D,1);

for ip = 1:npart

    lon = positions.lon2D(ip,:);
    lat = positions.lat2D(ip,:);
    depth = positions.depth3D(ip,:);
    %lon = unwrap(lon*pi/180)*180/pi;
    m_scatter(lon, lat, 1, depth, 'filled');
    %m_scatter(pos_ini(:,1),pos_ini(:,2), 1, '.','k')
end

colorbar
caxis([-300 0])
xlabel('Longitude')
ylabel('Latitude')
print('-djpeg','-r300','ariane_workplace/figures/2Dmap.jpg');
close(fig);

% figure
% scatter(pos_ini(:,1),pos_ini(:,2), 5, 'x')
% xlabel('lon')
% ylabel('lat')
% axis equal
% print('-djpeg','-r300','ariane_workplace/figures/initial_positions.jpg');

% -------------------- Trajectoires -------------------- %
% 
% figure
% hold on
% 
% for ip = 1:size(positions.lon2D,1)
%     scatter(positions.lon2D(ip,:), ...
%             positions.lat2D(ip,:), ...
%             10, positions.time, 'filled')
% end
% 
% colorbar
% xlabel('Longitude')
% ylabel('Latitude')
% title('Trajectories colored by time (months)')
% axis equal
% print('-djpeg','-r300','ariane_workplace/figures/2Dmap.jpg');

% dtraj = 30;
% fig = figure('Visible','off');
% m_proj('miller', 'lon', [min_lon-dtraj max_lon+dtraj], 'lat', [min_lat-dtraj max_lat+dtraj]);  % projection Miller
% m_coast('patch',[0.8 0.8 0.8],'edgecolor','k');        % continents gris
% m_grid('box','fancy','tickdir','out');
% 
% hold on
% 
% npart = size(positions.lon2D,1);
% for ip = 1:npart
%     lon = positions.lon2D(ip,:);
%     lat = positions.lat2D(ip,:);
%     depth = positions.depth3D(ip,:);
%     lon = unwrap(lon*pi/180)*180/pi;  % éviter le saut ±180°
%     
%     % Scatter sur la projection
%     m_scatter(lon, lat, 1, depth, 'filled');  
%     m_scatter(pos_ini(:,1),pos_ini(:,2), 1, '.','k')
% end
% 
% colorbar
% %caxis([-300 0])
% xlabel('Longitude')
% ylabel('Latitude')
% print('-djpeg','-r300','ariane_workplace/figures/2Dmap.jpg');
% close(fig);


% figure
% hold on
% 
% for ip = 1:size(positions.depth3D,1)
%     plot(positions.time, positions.depth3D(ip,:))
% end

% %set(gca,'YDir','reverse')
% xlabel('Time')
% ylabel('Depth (m)')
% title('Vertical evolution of particles')
% grid on
% print('-djpeg','-r300','ariane_workplace/figures/depth_timeseries.jpg');

% fig = figure('Visible','off');
% hold on
% 
% for ip = 1:size(positions.lon2D,1)
%     plot3(positions.lon2D(ip,:), ...
%           positions.lat2D(ip,:), ...
%           -positions.depth3D(ip,:))
% end
% 
% xlabel('Longitude')
% ylabel('Latitude')
% zlabel('Depth (m)')
% title('3D particle trajectories')
% set(gca,'ZDir','reverse')
% grid on
% view(3)
% print('-djpeg','-r300','ariane_workplace/figures/3Dmap.jpg');
% close(fig);

