package eccs.com.modules.jrxml.corteparcial.dto;

import jakarta.validation.constraints.NotNull;
import lombok.Data;

@Data
public class CorteParcialPdfRequestDto {

    @NotNull(message = "id_corte es requerido")
    private Integer id_corte;
    private Integer id_empleado_genera;
}
