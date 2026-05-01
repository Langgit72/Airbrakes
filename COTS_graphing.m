D = readtable("FlightData/Altitude_Velocity_Apr_2025.csv");
altitude = D.ALT;
velocity = D.VERTV;
velocity_magnitude = (D.VERTV.^2 + D.HORZV.^2).^.5;
time = D.UTCTIME;

pressure = altitude_2_pressure(altitude);
temperature = altitude_2_temperature(altitude);
density = altitude_2_density(altitude);
dynamic_pressure = (density./2).*((.3048.*velocity).^2);

[maxAltitude,maxAltitudeIndex]=max(altitude);
maxAltitudeTime = time(maxAltitudeIndex);

[maxVelocity, maxVelocityIndex]=max(velocity);
maxVelocityTime = time(maxVelocityIndex);

[maxQ, maxQIndex]=max(dynamic_pressure);
maxQTime = time(maxQIndex);

fail_safe_deploy = 6500;
absolute_difference = abs(altitude(1:300,:) - fail_safe_deploy);
[failSafe,failSafeIndex]=min(absolute_difference);
failSafeTime = time(failSafeIndex);

subplot(3,2,1)
p1 = plot(time,altitude,Color = 'r');
xlabel('UTC Time');
ylabel('Altitude (AGL) (ft)');

subplot(3,2,2)
p2 = plot(time,velocity,Color='b');
%datatip(p2,maxVelocityTime,maxVelocity);
%datatip(p2,failSafeTime,velocity(failSafeIndex));
xlabel('UTC Time');
ylabel('Vertical velocity (ft/s)'); 


subplot(3,2,3);
plot(time, pressure, Color='b');
xlabel('UTC Time');
ylabel('Pressure (hPa)');

subplot(3,2,4);
plot(time, temperature, Color='g');
xlabel('UTC Time');
ylabel('Temperature (°C)');


subplot(3,2,5);
plot(time, density, Color='r');
xlabel('UTC Time');
ylabel('density (kg/m^3)');


subplot(3,2,6);
plot(time, dynamic_pressure, Color='m');
xlabel('UTC Time');
ylabel('Dynamic Pressure (Pa)');




subplot(1,1,1)
p1 = plot(time,altitude,Color = 'r');
xlabel('UTC Time');
ylabel('Altitude (AGL) (ft)');



function T = altitude_2_temperature(h_f)
    T0 = 15; % °C
    L  = .0065; %K/m
    h = h_f.*.305;
    T = T0 - L.*h;
end

function P = altitude_2_pressure(h_f)
    P0 = 1013.25; %hPa
    L = .0065; %K/m
    T0 = 288.15; % K
    g = 9.80665; % m/s^2
    M = .02896; % kg/mol
    R = 8.31446; % J/(mol*K)
    h = h_f*.305;
    P=P0.*((1+(L.*h)/T0).^(-g.*M/(R.*L)));
end

function rho = altitude_2_density(h_f)
    P = altitude_2_pressure(h_f); %hPa
    T = altitude_2_temperature(h_f); %°C
    R_s = 287; %J/(kg·K);
    rho = (P.*100)./((T+273.15).*R_s);
end



