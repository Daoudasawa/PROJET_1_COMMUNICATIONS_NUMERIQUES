function diagramme_oeil(z, L, idx0, nSeg, delta)
% DIAGRAMME_OEIL  Superpose nSeg segments de 2*Ts de Re(z) centres sur les instants de decision.
%   idx0 : indice MATLAB du 1er instant de decision ideal ; delta : decalage teste (echantillons)
    t = (-L:L-1) / L;                                   % temps en unites de Ts
    hold on;
    for k = 0:nSeg-1
        i0 = idx0 + k*L - L;
        plot(t, real(z(i0:i0+2*L-1)), 'Color', [0 0.3 0.8 0.2]);
    end
    xline(delta/L, 'r--', 'LineWidth', 1.5);            % instant d'echantillonnage utilise
    xline(0, 'k:');
    grid on; xlabel('Temps (unites de T_s)'); ylabel('Re\{z\}');
    title(sprintf('Oeil, decalage = %+d echantillon(s)', delta));
end
