package eccs.com.modules.pos.selector.service;

import eccs.com.core.dtos.ResponseDto;
import eccs.com.core.middleware.JsonParserMiddleware;
import eccs.com.modules.pos.selector.dto.SelectorEspecialidadesRequestDto;
import eccs.com.modules.pos.selector.query.SelectorQuery;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
public class SelectorServiceImpl implements SelectorService {

    private final SelectorQuery selectorQuery;
    private final JsonParserMiddleware jsonParserMiddleware;

    @Override
    public ResponseDto<Object> getSelectorEspecialidades(SelectorEspecialidadesRequestDto request) {
        ResponseDto<Object> response = new ResponseDto<>();
        try {
            Object result = jsonParserMiddleware.parseFunction(
                selectorQuery.getSelectorEspecialidades(
                    request.getId_producto(),
                    request.getId_sucursal(),
                    request.getId_venta(),
                    request.getId_empleado(),
                    request.getPrecio(),
                    request.getTamano(),
                    request.getProducto_descripcion(),
                    request.getId_precio()
                )
            );
            response.setSuccess(true);
            response.setTitulo("ECCS - POS - SELECTOR");
            response.setMensaje("Selector de especialidades.");
            response.setResponse(result);
        } catch (Exception e) {
            response.setSuccess(false);
            response.setTitulo("ECCS - POS - SELECTOR");
            response.setMensaje("Error: " + e.getMessage());
            response.setResponse(null);
        }
        return response;
    }
}
