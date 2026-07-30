function [img] = processing_step1(depth_map,img)
row = size(depth_map,1);
col = size(depth_map,2);

for i = 1:row
    for j = 1:col
        if depth_map(i,j) < 1
            img(i, j, :) = [255, 0, 255];
        end
    end
end

