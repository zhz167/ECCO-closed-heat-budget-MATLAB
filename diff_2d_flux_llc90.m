function [diff_u_flux,diff_v_flux] = diff_2d_flux_llc90(u_flux,v_flux)
% DIFF_2D_FLUX_LLC90_MATLAB  MATLAB version of diff_2d_flux_llc90
%
% USAGE:
%   diff_flux = diff_2d_flux_llc90_matlab(flux)
% INPUT:
%   flux - struct with fields:
%          .X = u_flux  (array)
%          .Y = v_flux  (array)
%
% ASSUMPTIONS about array shapes (change if your arrays differ):
%   We follow the shape conventions used in the previous MATLAB code:
%   - u_flux  (flux.X) has dimensions: [ntime, ntile, nk, nj, ni_g]
%   - v_flux  (flux.Y) has dimensions: [ntime, ntile, nk, nj_g, ni]
%   That is: time first, tile second, vertical k third, then j/j_g and i/i_g.
%
% OUTPUT:
%   diff_flux - struct with fields:
%       .X = diff_u_flux (size [ntime, ntile, nk, nj, ni])  (renamed i_g -> i)
%       .Y = diff_v_flux (size [ntime, ntile, nk, nj, ni])  (renamed j_g -> j)
%
% NOTE:
%   - This function implements the same tile-specific boundary-fill logic as your Python code.
%   - If your input arrays have different dim order, permute them to match the assumptions above,
%     or modify indexing accordingly.
%   - Memory: avoid making unnecessary copies for very large arrays; you can operate in-place if needed.

% sizes
sz_u = size(u_flux); % [ntime, ntile, nk, nj, ni_g]
sz_v = size(v_flux); % [ntime, ntile, nk, nj_g, ni]

ni_g = sz_u(1); nj = sz_u(2); ntile = sz_u(3); nk = sz_u(4); % size for u
ni = sz_v(1); nj_g = sz_v(2); % size for v

% --- pad u_flux along i_g by one at the end (i_g -> i_g+1) ---
u_flux_padded = nan(ni_g+1,nj,ntile,nk);
u_flux_padded(1:ni_g,:,:,:,:) = u_flux; % copy original into first ni_g positions

% --- pad v_flux along j_g by one at the end (j_g -> j_g+1) ---
v_flux_padded = nan(ni,nj_g+1,ntile,nk);
v_flux_padded(:,1:nj_g,:,:,:) = v_flux;

% --- u flux padding replacements ---
for tile = 1:3
    src_tile = tile + 3;
    u_flux_padded(ni_g+1,:,tile,:) = u_flux(1,:,src_tile,:);
end

for tile = 4:6
    src_tile = 14 - tile;
    src_slice = flip(v_flux(:,1,src_tile,:),1);
    u_flux_padded(ni_g+1,:,tile,:) = src_slice;
end

u_flux_padded(ni_g+1,:,7,:) = u_flux(1,:,8,:);

for tile = 8:9
    src_tile = tile + 1;
    u_flux_padded(ni_g+1,:,tile,:) = u_flux(1,:,src_tile,:);
end

for tile = 11:12
    src_tile = src_tile+1;
    u_flux_padded(ni_g+1,:,tile,:) = u_flux(1,:,src_tile,:);
end

% --- v flux padding replacements ---
for tile = 1:2
    src_tile = tile+1;
    v_flux_padded(:,nj_g+1,tile,:) = v_flux(:,1,src_tile,:);
end

src_slice = flip(u_flux(1,:,7,:),2);
v_flux_padded(:,nj_g+1,3,:) = src_slice;

for tile = 4:6
    src_tile = tile+1;
    v_flux_padded(:,nj_g+1,tile,:) = v_flux(:,1,src_tile,:);
end

src_slice = flip(u_flux(1,:,11,:),2);
v_flux_padded(:,nj_g+1,7,:) = src_slice;

for tile = 8:10
    src_tile = tile+3;
    v_flux_padded(:,nj_g+1,tile,:) = v_flux(:,1,src_tile,:);
end

for tile = 11:13
    src_tile = 14-src_tile;
    src_slice = flip(u_flux(1,:,src_tile,:),2);
    v_flux_padded(:,nj_g+1,tile,:) = src_slice;
end

% --- take differences --- 
diff_u_flux = diff(u_flux_padded, 1, 1);  % difference along 1st dim (i_g)
diff_v_flux = diff(v_flux_padded, 1, 2);  % difference along 2nd dim (j_g)

end
