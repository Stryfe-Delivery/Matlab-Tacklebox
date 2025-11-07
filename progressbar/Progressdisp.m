classdef Progressdisp < handle
    % PROGRESSDISP: Ultra-fast progress display for high-frequency loops
    %
    % Optimized for minimal overhead - updates display only periodically
    % to avoid performance degradation in tight loops.
    % Popular repos were causing 4-8x slowdown of code, this is 10pct or less overhead
    %
    % USAGE:
    %   obj = Progressdisp(nIter, updateInterval)
    %
    %   Input arguments:
    %       - nIter: Total number of iterations
    %       - updateInterval: How often to update display (default: 1000 iterations)
    %
    %   EXAMPLE:
    %       Displayer = Progressdisp(300000, 1000); % Update every 1000 iterations
    %       for i = 1:300000
    %           Displayer.update(i);
    %           % Your computation here
    %       end
    %       Displayer.finish();
    
    properties (Access = private)
        nIter
        updateInterval
        lastUpdate
        startTime
        displayedLength
        useCarriageReturn
    end
    
    methods
        function obj = Progressdisp(nIter, updateInterval)
            if nargin < 2
                updateInterval = max(1, round(nIter / 100)); % Default: 100 updates total
            end
            
            obj.nIter = nIter;
            obj.updateInterval = updateInterval;
            obj.lastUpdate = 0;
            obj.displayedLength = 0;
            
            % Check if carriage return works in this environment
            obj.useCarriageReturn = usejava('desktop');
            
            fprintf('Progress: 0/%d', nIter);
            obj.displayedLength = 10 + length(num2str(nIter));
            obj.startTime = tic;
        end
        
        function update(obj, currentIter)
            % Only update display if enough iterations have passed
            if currentIter - obj.lastUpdate >= obj.updateInterval || currentIter == obj.nIter
                obj.lastUpdate = currentIter;
                
                % Simple progress text
                if obj.useCarriageReturn
                    % Use carriage return for in-place update (cleaner)
                    progressText = sprintf('\rProgress: %d/%d', currentIter, obj.nIter);
                else
                    % Use backspaces (fallback)
                    progressText = [repmat('\b', 1, obj.displayedLength), ...
                                   'Progress: ', num2str(currentIter), '/', num2str(obj.nIter)];
                end
                
                fprintf(progressText);
                obj.displayedLength = 10 + length(num2str(currentIter)) + length(num2str(obj.nIter));
            end
        end
        
        function finish(obj, message)
            if nargin < 2
                message = 'Complete';
            end
            
            % Clear progress display
            if obj.useCarriageReturn
                fprintf('\r%s\n', message);
            else
                fprintf(repmat('\b', 1, obj.displayedLength));
                fprintf('%s\n', message);
            end
            
            % Show timing info
            elapsed = toc(obj.startTime);
            fprintf('Elapsed time: %.2f seconds\n', elapsed);
        end
    end
end
