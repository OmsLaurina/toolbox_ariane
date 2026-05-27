
dx_init = 1;

min_lon = -180;
max_lon = 180;

min_lat = -80;
max_lat = 80;

[xg,yg] = meshgrid(min_lon:dx_init:max_lon, ...
    min_lat:dx_init:max_lat);

meshmask = 'ariane_workplace/currents/NEMO_historical/CPL-piCtl-DGVM_mesh_mask.nc'; % sprintf('meshmask_%s.nc',name_curr);

zw = double(ncread(meshmask,'gdepw_0'));

iz = 10;

depth0 = abs(zw(iz));

pos_xyz = [xg(:), ...
    yg(:), ...
    repmat(depth0,numel(xg),1)];

pos_ijk = geo2index(pos_xyz,meshmask);