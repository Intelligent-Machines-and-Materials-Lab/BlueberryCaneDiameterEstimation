
bush = 9;
%branch_numbers = [1,2,3];
%file_numbers = [240];
% bush 9 stuff
file_numbers = [180,210,240,270,300,330,360,390,420,450,480,510,540];
branch_numbers = [2,3];





% update v if particular bush doesn't include a particular branch
for v = 2:3
    figure(v);
    hold on;
    xlabel('Images (bush moving from left bound to right bound of fov)');
    ylabel('Normalized Error for Estimate of GT Segment (%)');
    title(char(compose('Normalized Error As Robot Moves Past Bush %d' , bush)));
    gca.YTick = 0:5:50;
    grid on;
    if v == 1
        branch_1_GT_1 = animatedline('Color', 'orange','Marker', 'o', 'LineStyle', '-');
        branch_1_GT_2 = animatedline('Color', 'orange','Marker', '*', 'LineStyle', '-');
        branch_1_GT_3 = animatedline('Color', 'orange','Marker', 'x', 'LineStyle', '-');
        legend('Branch 1 GT 1', 'Branch 1 GT 2', 'Branch 1 GT 3', 'Location', 'northwest');
        yline(20, '--r', '20% Threshold', 'HandleVisibility', 'off');
        yline(10, '--o', '10% Threshold', 'HandleVisibility', 'off');
        yline(0, '--g', '0% Threshold', 'HandleVisibility', 'off');
        yline(-10, '--o', '-10% Threshold', 'HandleVisibility', 'off');
        yline(-20, '--r', '-20% Threshold', 'HandleVisibility', 'off');
    end
    if v == 2
        branch_2_GT_1 = animatedline('Color', 'red','Marker', 'o', 'LineStyle', '-');
        branch_2_GT_2 = animatedline('Color', 'red','Marker', '*', 'LineStyle', '-');
        branch_2_GT_3 = animatedline('Color', 'red','Marker', 'x', 'LineStyle', '-');
        legend('Branch 2 GT 1', 'Branch 2 GT 2', 'Branch 2 GT 3', 'Location', 'northwest');
        yline(20, '--r', '20% Threshold', 'HandleVisibility', 'off');
        yline(10, '--o', '10% Threshold', 'HandleVisibility', 'off');
        yline(0, '--g', '0% Threshold', 'HandleVisibility', 'off');
        yline(-10, '--o', '-10% Threshold', 'HandleVisibility', 'off');
        yline(-20, '--r', '-20% Threshold', 'HandleVisibility', 'off');
    end
    if v == 3
        branch_3_GT_1 = animatedline('Color', 'magenta','Marker', 'o', 'LineStyle', '-');
        branch_3_GT_2 = animatedline('Color', 'magenta','Marker', '*', 'LineStyle', '-');
        branch_3_GT_3 = animatedline('Color', 'magenta','Marker', 'x', 'LineStyle', '-');
        legend( 'Branch 3 GT 1','Branch 3 GT 2','Branch 3 GT 3', 'Location', 'northwest');
        yline(20, '--r', '20% Threshold', 'HandleVisibility', 'off');
        yline(10, '--o', '10% Threshold', 'HandleVisibility', 'off');
        yline(0, '--g', '0% Threshold', 'HandleVisibility', 'off');
        yline(-10, '--o', '-10% Threshold', 'HandleVisibility', 'off');
        yline(-20, '--r', '-20% Threshold', 'HandleVisibility', 'off');
    end
    for z = 1:size(file_numbers,2)
        folder_path = compose('/home/guest/Desktop/bush_%d/width_estimation_table_outputs', bush);
        table_path = char(fullfile(folder_path,char(compose('width_estimates_%04d_%d.csv', file_numbers(z), v))));
        temp_vals = readtable(table_path);
        temp_vals = table2array(temp_vals);
        relevant_vals = temp_vals(:,4);
        if v == 2
            addpoints(branch_2_GT_1,z,relevant_vals(1))
            addpoints(branch_2_GT_2,z,relevant_vals(2))
            addpoints(branch_2_GT_3,z,relevant_vals(3))
            drawnow;

        else
            addpoints(branch_3_GT_1,z,relevant_vals(1))
            addpoints(branch_3_GT_2,z,relevant_vals(2))
            addpoints(branch_3_GT_3,z,relevant_vals(3))
            drawnow;
        end
    end
    hold off;
end


