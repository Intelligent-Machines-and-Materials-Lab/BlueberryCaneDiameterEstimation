clear
tStart = tic;

bush = 9;

%[180,195,210,225,240,255,270,285,300,315,330,345,360,375,390,405,420,435,450,465,480,495,510,525,540];9 full
%[180,210,240,270,300,330,360,390,420,450,480,510,540];9 half
if bush == 9
    file_numbers = [180,210,240,270,300,330,360,390,420,450,480,510,540];
    branch_numbers = [2,3];
end

if bush == 5
    %file_numbers = [240,300,360,420,480,540];
    file_numbers = [240,360];
    branch_numbers = [1,2,3];
end
%insert for loop here that will do all these chicanery over and over again till its checked all the file data you painstakingly will have to collect :pensive:

%% Initial Data Parsing and Fixed camera intrinsics
fl_x = 902.9822998046875;
fl_y = 902.7744140625;
c_x = 956.554931640625;
c_y = 547.6815795898438;

% various tolerance/iteration variables
depth_change_tol = 5; %not sure if this will need constant changes, if an AI model where to handle this automation, this should be something it determines as well.
midline_deflection_theta_tol = 35;
midline_smoothing_iterations = 10;
smoothing_look_ahead = 15;
for z = 1:size(file_numbers,2)
    for v = 1:size(branch_numbers,2)
        % all pixel coordinates (components)
        filename = char(compose('/home/guest/Desktop/bush_%d/initial_spline_data/x_coords_%04d_%d.csv', bush,file_numbers(z),branch_numbers(v)));
        data_x = readtable(filename);
        filename = char(compose('/home/guest/Desktop/bush_%d/initial_spline_data/y_coords_%04d_%d.csv', bush,file_numbers(z),branch_numbers(v)));
        data_y = readtable(filename);
        data_x = table2array(data_x);
        data_y = table2array(data_y);
        data_x = data_x';
        data_y = data_y';
        data_x_y = [data_x, data_y];

        % endpoints of all segments
        filename = char(compose('/home/guest/Desktop/bush_%d/initial_spline_data/x_coords_clicked_%04d_%d.csv', bush,file_numbers(z),branch_numbers(v)));
        data_x_clicked = readtable(filename);
        filename = char(compose('/home/guest/Desktop/bush_%d/initial_spline_data/y_coords_clicked_%04d_%d.csv', bush,file_numbers(z),branch_numbers(v)));
        data_y_clicked = readtable(filename);
        data_x_clicked = table2array(data_x_clicked);
        data_y_clicked = table2array(data_y_clicked);
        data_x_clicked = data_x_clicked';
        data_y_clicked = data_y_clicked';
        x_y_clicked = [data_x_clicked, data_y_clicked];

        % ground truth points
        filename = char(compose('/home/guest/Desktop/bush_%d/initial_spline_data/GT_x_coords_clicked_%04d_%d.csv', bush,file_numbers(z),branch_numbers(v)));
        GT_data_x_clicked = readtable(filename);
        filename = char(compose('/home/guest/Desktop/bush_%d/initial_spline_data/GT_y_coords_clicked_%04d_%d.csv', bush,file_numbers(z),branch_numbers(v)));
        GT_data_y_clicked = readtable(filename);
        GT_data_x_clicked = table2array(GT_data_x_clicked);
        GT_data_y_clicked = table2array(GT_data_y_clicked);
        GT_data_x_clicked = GT_data_x_clicked';
        GT_data_y_clicked = GT_data_y_clicked';
        GT_x_y_clicked = [GT_data_x_clicked, GT_data_y_clicked];
        n_gt = size(GT_data_y_clicked, 1);

        [~, GT_bound_i] = ismember(GT_x_y_clicked, data_x_y, 'rows');

       
        for k = 1:2:n_gt
            if GT_bound_i(k) > GT_bound_i(k+1)
                tmp = GT_bound_i(k);
                GT_bound_i(k) = GT_bound_i(k+1);
                GT_bound_i(k+1) = tmp;
            end
        end

        % slopes per segment
        filename = char(compose('/home/guest/Desktop/bush_%d/initial_spline_data/m_per_seg_%04d_%d.csv',bush, file_numbers(z),branch_numbers(v)));
        slopes_per_segment = readtable(filename);
        slopes_per_segment = table2array(slopes_per_segment);
        N = size(slopes_per_segment,2);
        % generate perpendicular slopes for usage later
        m_p = zeros(1,N);
        for i = 1:N
            m_p(i) = -1 / slopes_per_segment(i);
        end

        % depth matrix
        filename = char(compose('/home/guest/Desktop/bush_%d/depth_data/depth_raw_transformed_%04d.csv', bush,file_numbers(z)));
        depth_matrix = readtable(filename);
        depth_matrix = table2array(depth_matrix);



        % create second criteria mask for edge detection based on rgb info
        filename = char(compose('/home/guest/Desktop/bush_%d/general_images/color_%04d.png', bush, file_numbers(z)));
        color_img = imread(filename);
        [color_img] = processing_step1(depth_matrix,color_img);
        imwrite(color_img, '/home/guest/LOOKATTHIS.png')
        %figure;
        %imshow(color_img)
        [BW,maskedRGBImage] = processing_step2(color_img);
        %figure;
        %imshow(maskedRGBImage)
        [rgb_based_mask] = processing_step3(BW,10000);
        %figure;
        %imshow(rgb_based_mask)

        %% Ground Truth for Error Analysis
        if bush == 9
            real_width_per_gt_section = [12.3,12.6,9.8;13.6,12.6,11.7];
        elseif bush == 5
            real_width_per_gt_section = [9.1,7.1,6.2;10.2,9.4,8.7;14.1,14.3,13.5];
        end
        estimated_width_per_gt_section = zeros(1,n_gt/2);

        %% Plotting existing data and collecting real position

        %image plot
        filename = char(compose('/home/guest/Desktop/bush_%d/general_images/depth_colorized_transformed%04d.png',bush, file_numbers(z)));
        current_img = imread(filename);
        figure;
        imshow(current_img)
        hold on;

        plot(c_x, c_y, '*', 'MarkerSize', 12, 'Color', 'b');
        axis equal;
        set(gca, 'YDir', 'reverse');
        xlabel('X pixel');
        ylabel('Y pixel');
        title('Widths Along Segmented Branch');
        grid on;

        %variables for checking every point / storage for for loop
        n = size(data_x, 1);
        segment_n = 1;
        x_y_clicked_n = 2;
        bound_x_1 = zeros(1,n);
        bound_y_1 = zeros(1,n);
        bound_x_2 = zeros(1,n);
        bound_y_2 = zeros(1,n);
        branch_midpoints_x = zeros(1,n);
        branch_midpoints_y = zeros(1,n);
        branch_midpoints_real_x = zeros(1,n);
        branch_midpoints_real_y = zeros(1,n);

        left_bound_y = zeros(1,n);
        left_bound_x = zeros(1,n);
        right_bound_y = zeros(1,n);
        right_bound_x = zeros(1,n);

        %from the skeleton segments, scan to find bounds of the targeted branch
        for i = 1:n

            %find bounds

            [left_bound_x(1,i),left_bound_y(1,i)] = scan_left(data_x(i),data_y(i),m_p(segment_n),depth_matrix,depth_change_tol,rgb_based_mask);
            [right_bound_x(1,i),right_bound_y(1,i)] = scan_right(data_x(i),data_y(i),m_p(segment_n),depth_matrix, depth_change_tol,rgb_based_mask);


            %find actual mid-line branch skeleton
            branch_midpoints_x(1,i) = floor((left_bound_x(1,i) + right_bound_x(1,i)) / 2);
            branch_midpoints_y(1,i) = floor((left_bound_y(1,i) + right_bound_y(1,i)) / 2);

            %plot bounds
            plot(left_bound_x(1,i),left_bound_y(1,i), 'ko', 'MarkerFaceColor', 'k','MarkerSize',2)
            plot(right_bound_x(1,i),right_bound_y(1,i), 'ko', 'MarkerFaceColor', 'k','MarkerSize',2)
            if ismember(i, GT_bound_i)
                plot([left_bound_x(1,i),right_bound_x(1,i)],[left_bound_y(1,i),right_bound_y(1,i)], 'r', 'LineWidth',2)
            else
                plot([left_bound_x(1,i),right_bound_x(1,i)],[left_bound_y(1,i),right_bound_y(1,i)], 'b')
            end
            % update variables for differing segments
            if data_x(i) == x_y_clicked(x_y_clicked_n, 1) && data_y(i) == x_y_clicked(x_y_clicked_n, 2)
                segment_n = segment_n + 1;
                x_y_clicked_n = x_y_clicked_n + 1;
            end
        end

        %plot midpoints + correct
        [branch_midpoints_x_corrected, branch_midpoints_y_corrected] = mid_line_correction(branch_midpoints_x,branch_midpoints_y,midline_deflection_theta_tol,n,smoothing_look_ahead);
        if smoothing_look_ahead > 1
            while smoothing_look_ahead ~= 1
                smoothing_look_ahead = smoothing_look_ahead -1 ;
                for i = 1:(midline_smoothing_iterations-1)
                    [branch_midpoints_x_corrected, branch_midpoints_y_corrected] = mid_line_correction(branch_midpoints_x_corrected,branch_midpoints_y_corrected,midline_deflection_theta_tol,n,smoothing_look_ahead);
                end
            end
        end
        plot(branch_midpoints_x_corrected(1, :),branch_midpoints_y_corrected(1, :), 'r')
        hold off;

        % calculate real midpoints & bounds based on depth data and corrected
        % midpoints
        for i = 1:n
            branch_midpoints_real_x(1,i) = ( (branch_midpoints_x_corrected(1,i) - c_x) * depth_matrix(branch_midpoints_y_corrected(1,i), branch_midpoints_x_corrected(1,i)) / fl_x );
            branch_midpoints_real_y(1,i) = ( (branch_midpoints_y_corrected(1,i) - c_y) * depth_matrix(branch_midpoints_y_corrected(1,i), branch_midpoints_x_corrected(1,i)) / fl_y );
            
            bound_x_1(1,i) = ( (left_bound_x(1,i) - c_x)*depth_matrix(branch_midpoints_y_corrected(1,i),branch_midpoints_x_corrected(1,i)) / fl_x);
            bound_y_1(1,i) = ( (left_bound_y(1,i) - c_y)*depth_matrix(branch_midpoints_y_corrected(1,i),branch_midpoints_x_corrected(1,i)) / fl_y);
            bound_x_2(1,i) = ( (right_bound_x(1,i) - c_x)*depth_matrix(branch_midpoints_y_corrected(1,i),branch_midpoints_x_corrected(1,i)) / fl_x);
            bound_y_2(1,i) = ( (right_bound_y (1,i)- c_y)*depth_matrix(branch_midpoints_y_corrected(1,i),branch_midpoints_x_corrected(1,i)) / fl_y);
        end

        % real widths based on bounds
        widths_along_branch = zeros(1,n);

        for i = 1:n
            widths_along_branch(1,i) = sqrt( ( bound_x_2(1,i) - bound_x_1(1,i) )^2 + ( bound_y_2(1,i) - bound_y_1(1,i))^2 );
        end

        for i = 1:2:n_gt
            if i == 1
                estimated_width_per_gt_section(1,i) = mean(widths_along_branch(GT_bound_i(i):GT_bound_i(i+1)));
            else
                estimated_width_per_gt_section(1,(i+1)/2) = mean(widths_along_branch(GT_bound_i(i):GT_bound_i(i+1)));
            end
        end

        widths_along_branch_med = movmedian(widths_along_branch,10);
        widths_along_branch_mean = movmean(widths_along_branch, 40);

        %distances along branch
        distances_bewtween_branch = zeros(1,n);
        distances_bewtween_branch(1,1) = 0;
        distances_bewtween_branch_alt = zeros(1,n);
        distances_bewtween_branch_alt(1,1) = 0;

        for i = 2:n
            distances_bewtween_branch_alt(1,i) = sqrt( ( branch_midpoints_real_x(1,i) - branch_midpoints_real_x(1,i-1) )^2 + ( branch_midpoints_real_y(1,i) - branch_midpoints_real_y(1,i-1))^2 );
        end

        distances_bewtween_branch_alt = cumsum(distances_bewtween_branch_alt);


        %% final distance v width plot

        figure;
        hold on;
        plot(distances_bewtween_branch_alt(:), widths_along_branch(:), 'Color', '#FF8800');
        plot(distances_bewtween_branch_alt(:), widths_along_branch_med(:), 'Color', 'r');
        plot(distances_bewtween_branch_alt(:), widths_along_branch_mean(:), 'Color', 'g');
        xlabel('distance along branch (mm)');
        ylabel('branch width (mm)');
        title('Widths Along Segmented Branch (mm)');

        for i = 1:n_gt
            xline(distances_bewtween_branch_alt(GT_bound_i(i,1)), '--b')
        end

        grid on;
        legend('Raw Widths', 'Median Width (moving, 10)', 'Mean Width (moving, 40)', 'Ground Truth Bounds', 'Location', 'northwest');

        hold off;
        %% error calcs (short for calculations)

        all_the_goodies = zeros(n_gt/2, 4);
        for i = 1:(n_gt/2)
            all_the_goodies(i,1) = i;
            all_the_goodies(i,2) = real_width_per_gt_section(v,i);
            all_the_goodies(i,4) = ( (estimated_width_per_gt_section(i) - real_width_per_gt_section(v,i)) / real_width_per_gt_section(v ,i) ) * 100;
            all_the_goodies(i,3) = estimated_width_per_gt_section(i);
        end

        distances_between_markers = zeros(n_gt/2 - 1, 1);
        for i = 2:2:n_gt-2
            distances_between_markers(i/2) = distances_bewtween_branch_alt(GT_bound_i(i+1)) - distances_bewtween_branch_alt(GT_bound_i(i));
        end
        display_table_2 = array2table(distances_between_markers, 'VariableNames',{'Distance Between GT Segments (mm)'});
        display_table = array2table(all_the_goodies, 'VariableNames',{'GT Segment','Real Value (mm)', 'Estimated Value (mm)','Normalized Error (%)'});
        disp(display_table)
        disp(display_table_2)

        table_path1 = char(compose('/home/guest/Desktop/bush_%d/width_estimation_table_outputs/width_estimates_%04d_%d.csv',bush, file_numbers(z),branch_numbers(v)));
        writetable(display_table,table_path1)
        table_path2 = char(compose('/home/guest/Desktop/bush_%d/distance_between_segments/estimated_distance_bt_GT_%04d_%d.csv',bush, file_numbers(z),branch_numbers(v)));
        writetable(display_table_2,table_path2)

    end
end

elapsedTime = toc(tStart);
fprintf('Total execution time: %.4f seconds\n', elapsedTime);


%%%%