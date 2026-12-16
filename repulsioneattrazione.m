function repulsioneattrazione
    % Parametri del sistema
    N = 1000;                % Numero di particelle (regola questo valore per performance)
    dt = 0.02;             % Passo temporale
    num_steps = 10000;      % Numero di iterazioni
    A = 10; B = 0.5;       % Parametri per l'attrazione
    C = 15; D = 0.5;       % Parametri per la repulsione
    E = 20000; F = 20000;  % Condizione per non toccarsi

    % Parametri della traiettoria parabolica
    a = 0.01; b = 1; c = 2; % Coefficienti della parabola z = -a*x^2 + b*x + c
    x_increment = 0.05;    % Incremento lungo l'asse x per la pietra

    % Inizializzazione posizioni e velocità
    positions = rand(3, N) * 10;  % Posizioni iniziali (cubico 10x10x10)
    velocities = zeros(3, N);     % Velocità iniziali

    % Posizione iniziale della pietra
    positionsP = [0; 5; c];

    % scatter
    figure;
    scatter_handle = scatter3(positions(1, :), positions(2, :), positions(3, :), 10, "r", 'filled', '<');
    axis([0 10 0 10 0 10]);
    grid on;
    xlabel('X'); ylabel('Y'); zlabel('Z');
    view(3);
    hold on;
    pietra = scatter3(positionsP(1), positionsP(2), positionsP(3), 1000, "c", 'filled', 'o');

    % Simulazione
    for step = 1:num_steps
        forces = zeros(3, N); % Preallocazione delle forze

        % Calcolo delle forze in modo vettorializzato
        for i = 1:N
            for j = i+1:N
                % Calcolo della distanza tra particelle
                diff = positions(:, j) - positions(:, i);
                dist = norm(diff)^2;
                if dist > 0
                    % Calcolo delle forze attrattive e repulsive
                    F_attr = -A * (1/2 * B * dist) * exp(-B * dist^2);
                    F_rep = C * (1/2 * D * dist) * exp(-D * dist^2);
                    F_srep = E * (1/2 * F * sqrt(dist)) * exp(-F * sqrt(dist));
                    F_total = (F_attr + F_rep + F_srep) * (diff/dist);

                    % Aggiornamento delle forze (azione-reazione)
                    forces(:, i) = forces(:, i) + F_total;
                    forces(:, j) = forces(:, j) - F_total;
                end
            end

            % Calcolo della forza repulsiva dalla pietra
            diffP = positions(:, i) - positionsP;
            distP = norm(diffP)^2;
            if distP < 5
                F_rep_pietra =C^2*(1/(distP^2))*(diffP*2 / norm(diffP));
                forces(:, i) = forces(:, i) + F_rep_pietra;
                
            else
            if distP > 5
                 F_rep_pietra =C^2*(1/(distP^3))*(diffP/norm(diffP));
                forces(:, i) = forces(:, i) + F_rep_pietra;
            end
            end
        end

        % Aggiornamento delle velocità e posizioni
        velocities = velocities + dt * forces;
        positions = positions + dt * velocities;

        % Aggiornamento della posizione della pietra (traiettoria parabolica)
        positionsP(1) = positionsP(1) + x_increment; % Incremento lungo x
        positionsP(3) = -2*a * positionsP(1)^2 + b * positionsP(1) + c; % Aggiornamento z (parabola)

        % Aggiornamento del grafico
        set(scatter_handle, 'XData', positions(1, :), 'YData', positions(2, :), 'ZData', positions(3, :));
        set(pietra, 'XData', positionsP(1), 'YData', positionsP(2), 'ZData', positionsP(3));
        drawnow limitrate;
    end
end
