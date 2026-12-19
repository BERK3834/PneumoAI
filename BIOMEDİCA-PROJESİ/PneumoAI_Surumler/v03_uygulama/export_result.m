function export_result(result, destination)
% Export only upon explicit user action; never overwrite existing files.
assert(~isfile(destination),'Pneumo:OutputExists','Report already exists; choose another name.');
report = rmfield(result,{'OriginalGray','Previews','SourceFile'});
report.CreatedAt = char(datetime('now','Format','yyyy-MM-dd HH:mm:ss'));
report.Privacy = 'Source path and image pixels omitted. Local research report, not a medical report.';
pneumo.write_json(destination,report);
end
