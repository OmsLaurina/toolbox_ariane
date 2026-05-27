function pos_ijk = geo2index_v4(pos_xyz, meshmask)

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Convert geographic coordinates to Ariane indices
%% Method : find the fractional positions of the particle in the grid cell
%% final index = index + local fractional position
%% INPUTS:
%%   pos_xyz  : [N x 3]
%%              columns = [lon lat depth]
%%
%%   meshmask : NEMO meshmask file containing:
%%                - nav_lon
%%                - nav_lat
%%                - gdept_1d
%%
%% OUTPUT:
%%   pos_ijk  : [N x 3]
%%              columns = [fi fj fk]
%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% -------------------- READ GRID (T-grid) -------------------- %%

xt = squeeze(ncread(meshmask,'xt'));   
yt = squeeze(ncread(meshmask,'yt'));  
zt = squeeze(ncread(meshmask,'zt')); 

tmask = squeeze(ncread(meshmask,'tmask2'));
tmask2D = tmask(:,:,1);

zt = -abs(zt(:));

[nx, ny] = size(xt);
nz = length(zt);

%% -------------------- INPUT -------------------- %%

lon = pos_xyz(:,1);
lat = pos_xyz(:,2);
dep = -abs(pos_xyz(:,3));

N = size(pos_xyz,1);

fi = nan(N,1);
fj = nan(N,1);
fk = nan(N,1);

%% ===================== LOOP ===================== %%

for n = 1:N

    lon_n = lon(n);
    lat_n = lat(n);
    dep_n = dep(n);

    %% =========================================================
    %% 1) HORIZONTAL LOCATION
    %% =========================================================

    % Spherical distance
    R = 6371000;
    
    lat1 = deg2rad(lat_n);
    lon1 = deg2rad(lon_n);
    
    lat2 = deg2rad(yt(:));
    lon2 = deg2rad(xt(:));
    
    a = sin((lat2-lat1)/2).^2 + cos(lat1).*cos(lat2).*sin((lon2-lon1)/2).^2;
    dist = 2*R*asin(sqrt(a));
    [~, ind] = min(dist);

    [ii, jj] = ind2sub([nx, ny], ind);

    %% land filter (same cell for lon & lat)
    if tmask2D(ii,jj) < 1
        continue
    end

    %% =========================================================
    %% 2) LONGITUDE FRACTION (fi)
    %% =========================================================

    if ii < nx
        dx = xt(ii+1,jj) - xt(ii,jj);
        if dx ~= 0
            fi(n) = ii + (lon_n - xt(ii,jj)) / dx;
        else
            fi(n) = ii;
        end
    else
        fi(n) = ii;
    end

    %% =========================================================
    %% 3) LATITUDE FRACTION (fj)
    %% =========================================================

    if jj < ny
        dy = yt(ii,jj+1) - yt(ii,jj);
        if dy ~= 0
            fj(n) = jj + (lat_n - yt(ii,jj)) / dy;
        else
            fj(n) = jj;
        end
    else
        fj(n) = jj;
    end

    %% =========================================================
    %% 4) DEPTH FRACTION (fk)
    %% =========================================================

    [~, kk] = min(abs(zt - dep_n));

    if kk > 1 && kk < nz
        dz = zt(kk+1) - zt(kk);
        if dz ~= 0
            fk(n) = kk + (dep_n - zt(kk)) / dz;
        else
            fk(n) = kk;
        end
    else
        fk(n) = kk;
    end

end

%% -------------------- OUTPUT -------------------- %%

pos_ijk = [fi fj fk];

end