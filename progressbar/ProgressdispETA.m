classdef ProgressdispETA < handle
    properties (Access = private)
        nIter
        updateInterval
        lastUpdate
        startTime
        fixedWidth
    end

    % progress bar with ETA provided
    % tradeoff ETA accuracy for low overhead
    % update interal of around 1pct of nIter keeps overhead low

    
    methods
        function obj = Progressdisp(nIter, updateInterval)
            if nargin < 2
                updateInterval = max(1, round(nIter / 100));
            end
            
            obj.nIter = nIter;
            obj.updateInterval = updateInterval;
            obj.lastUpdate = 0;
            obj.startTime = tic;
            
            % Fixed width based on maximum possible digits
            nDigits = length(num2str(nIter));
            obj.fixedWidth = nDigits * 2 + 10; % "XXX/XXX | ETA"
            
            fprintf('%d/%d | --', 0, nIter);
        end
        
        function update(obj, currentIter)
            if currentIter - obj.lastUpdate >= obj.updateInterval || currentIter == obj.nIter
                % Always backspace the same fixed amount
                fprintf(repmat('\b', 1, obj.fixedWidth));
                
                % Simple time estimation
                if currentIter > 1
                    elapsed = toc(obj.startTime);
                    remaining = (elapsed / currentIter) * (obj.nIter - currentIter);
                    if remaining < 60
                        eta = sprintf('%.0fs', remaining);
                    else
                        eta = sprintf('%.0fm', remaining/60);
                    end
                else
                    eta = '--';
                end
                
                % Print new progress (will be truncated/padded to fixed width)
                progress = sprintf('%d/%d | %s', currentIter, obj.nIter, eta);
                fprintf('%-*s', obj.fixedWidth, progress);
                
                obj.lastUpdate = currentIter;
            end
        end
        
        function finish(obj)
            fprintf(repmat('\b', 1, obj.fixedWidth));
            fprintf('Done: %.1fs\n', toc(obj.startTime));
        end
    end
end
