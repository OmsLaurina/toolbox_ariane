function pos_ijk = geo2index_v3(pos_xyz, meshmask)

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Convert geographic coordinates to Ariane indices
%% Method : find the fractional positions of the particle in the grid cell
%% final index = index + local fractional position
%% INPUTS:
%%   pos_xyz  : [N x 3]
%%              columns = [lon lat depth]
%%
%%   meshmask : NEMO meshmask file containing:
%%                - glamu
%%                - gphiv
%%                - gdepw
%%
%% OUTPUT:
%%   pos_ijk  : [N x 3]
%%              columns = [fi fj fk]
%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% ---------------- GRID ---------------- %%
xu = squeeze(ncread(meshmask,'xu'));
yv = squeeze(ncread(meshmask,'yv'));
zw = -abs(squeeze(ncread(meshmask,'zw')));

tmask = squeeze(ncread(meshmask,'tmask2'));
tmask2D = tmask(:,:,1);

[nx, ny] = size(xu);
nz = length(zw);

N = size(pos_xyz,1);

lon = pos_xyz(:,1);
lat = pos_xyz(:,2);
dep = -abs(pos_xyz(:,3));

fi = nan(N,1);
fj = nan(N,1);
fk = nan(N,1);

%% ================= LOOP ================= %%
for n = 1:N

    lon_n = lon(n);
    lat_n = lat(n);
    dep_n = dep(n);

    %% =========================================================
    %% LONGITUDE
    %% =========================================================
    [~, ind_lon] = min(abs(xu(:) - lon_n));

    ii = mod(ind_lon-1, nx) + 1;
    jj = floor((ind_lon-1)/nx) + 1;

    if tmask2D(ii,jj) < 1
        continue
    end

    if (ii < nx)
        fi(n) = ii + (lon_n - xu(ii,jj)) / (xu(ii+1,jj) - xu(ii,jj));
    elseif (ii > 1)
        fi(n) = ii - (lon_n - xu(ii,jj)) / (xu(ii-1,jj) - xu(ii,jj));
    else
        fi(n) = ii;
    end

    %% =========================================================
    %% LATITUDE
    %% =========================================================
    [~, ind_lat] = min(abs(yv(:) - lat_n));

    jj = mod(ind_lat-1, ny) + 1;
    ii = floor((ind_lat-1)/ny) + 1;

    if tmask2D(ii,jj) < 1
        continue
    end

    if (jj < ny)
        fj(n) = jj + (lat_n - yv(ii,jj)) / (yv(ii,jj+1) - yv(ii,jj));
    elseif (jj > 1)
        fj(n) = jj - (lat_n - yv(ii,jj)) / (yv(ii,jj-1) - yv(ii,jj));
    else
        fj(n) = jj;
    end

    %% =========================================================
    %% DEPTH
    %% =========================================================
    [~, kk] = min(abs(zw - dep_n));

    if (kk > 1 && kk < nz)
        fk(n) = kk + (dep_n - zw(kk)) / (zw(kk+1) - zw(kk));
    else
        fk(n) = kk;
    end


end

pos_ijk = [fi fj fk];

end