format long
fram_bytes = uint8([33 209 93 78]);
p_ref = typecast(fram_bytes,'single');
p_ref_fault = 1314771233; typecast(fram_bytes, 'int32')



function output = get_height(fileName)
    output = readtable("FlightData/"+fileName+".csv").Var6;
end

h_fault = [get_height("4_0");get_height("5_0");get_height("7_0");get_height("8_0");get_height("9_0");get_height("10_0");get_height("10_1");get_height("10_2");;get_height("11_0");get_height("11_1");get_height("12_0")];

P = pr_ref_fault.*(1-h_fault./44330).^(1/.1903);
h = 44330.*(1-(P./p_ref_fault).^.1903);
t = linspace(1,length(h),length(h));

length(h)

plot(t, h);
xlabel('Time Index');
ylabel('Height (meters)');
title('Height vs Time');
grid on;