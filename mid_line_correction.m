function [mid_point_x, mid_point_y] = mid_line_correction(mid_point_x,mid_point_y, midline_deflection_theta_tol, num_points,n)
    
    out_x = mid_point_x;
    out_y = mid_point_y;

    for i = 1+n:(num_points-n)
        % headings of segments AB and BC
        theta_ab = atan2d(mid_point_y(i) - mid_point_y(i-n), mid_point_x(i) - mid_point_x(i-n));
        theta_bc = atan2d(mid_point_y(i+n) - mid_point_y(i), mid_point_x(i+n) - mid_point_x(i));
        
        theta_deflection = theta_bc - theta_ab;
       
        % smooth the midpoint if the deflection exceeds tolerance
        if abs(theta_deflection) >= midline_deflection_theta_tol
            out_x(i) = round((mid_point_x(i+n) + mid_point_x(i-n)) / 2);
            out_y(i) = round((mid_point_y(i+n) + mid_point_y(i-n)) / 2);
        end
    end

    mid_point_x = out_x;
    mid_point_y = out_y;
end



