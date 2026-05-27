% lonU = double(ncread(ncfile,'xu'));
% latV = double(ncread(ncfile,'yv'));
% zw   = double(ncread(ncfile,'zw'));
% 
% tmask   = double(ncread(ncfile,'tmask'));
% tmask2   = double(ncread(ncfile,'tmask2'));
% 
% fprintf('lat min/max model: %.2f %.2f\n', min(latV(:)), max(latV(:)))
% fprintf('lon min/max model: %.2f %.2f\n', min(lonU(:,1)), max(lonU(:,1)))
% 
% shift_lon_factor = 0;
% if min(lonU(:)) > max(pos_ini(:,1))
%     shift_lon_factor = 360;
% elseif max(lonU(:)) < min(pos_ini(:,1))
%     shift_lon_factor = -360;
% end

%% -------------------- Convert initial positions -------------------- %%
% 
% pos_ini_xyz = NaN(size(pos_ini,1),3);
% mask2D = squeeze(tmask2(:,:,1));
% 
% for ipts = 1:size(pos_ini,1)
% 
%     lonp = pos_ini(ipts,1) + shift_lon_factor;
%     latp = pos_ini(ipts,2);
%     zp   = pos_ini(ipts,3);
% 
%     % --- distance géographique correcte (approx sphérique) ---
%     dlon = (lonU - lonp) .* cosd(latp);
%     dlat = (latV - latp);
% 
%     dist2 = dlon.^2 + dlat.^2;
%     dist2(mask2D < 0.5) = Inf;
% 
%     % --- point le plus proche océan ---
%     [~, ind] = min(dist2(:));
%     [ix, iy] = ind2sub(size(lonU), ind);
% 
%     % --- profondeur ---
%     [~, iz] = min(abs(zw - zp));
% 
%     pos_ini_xyz(ipts,:) = [ix+0.5, iy+0.5, iz+0.5];
% 
% end
% 
% disp(['Number of particles generated: ',num2str(size(pos_ini_xyz,1))])