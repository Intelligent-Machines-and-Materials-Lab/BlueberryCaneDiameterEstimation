function [border_pixel_x, border_pixel_y] = scan_right(x_prev,y_prev,m_p,depth_matrix,depth_change_tol,rgb_based_mask)

previous_depth = depth_matrix(y_prev,x_prev);
non_accounted_increase = 0;
step = 1;
while true
    x_cur = x_prev + 1;
    y_cur = y_prev + m_p + non_accounted_increase;

    if floor(y_cur) == y_prev 
        non_accounted_increase = non_accounted_increase + m_p;
    end

    if abs(non_accounted_increase) > 0.75
        if non_accounted_increase < 0
            y_cur = floor(y_prev) - 1;
        else
            y_cur = floor(y_prev) + 1;
        end
    else
        y_cur = floor(y_cur);
    end

    current_depth = depth_matrix(y_cur,x_cur);
    depth_change = abs(current_depth - previous_depth);
    within_mask = rgb_based_mask(y_cur,x_cur);

    if (depth_change > depth_change_tol || ~within_mask) && ~(step == 1)
        if step == 1 && depth_change < depth_change_tol*2
            previous_depth = depth_matrix(y_cur,x_cur);
            x_prev = x_cur;
            y_prev = floor(y_cur);
            step = step + 1;
        else
            border_pixel_y = y_prev;
            border_pixel_x = x_prev;
            break
        end
        
    else
        previous_depth = depth_matrix(y_cur,x_cur);
        x_prev = x_cur;
        y_prev = floor(y_cur);
        step = step + 1;
    end
end
end