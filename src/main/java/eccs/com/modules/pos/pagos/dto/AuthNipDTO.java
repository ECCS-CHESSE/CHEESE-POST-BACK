package eccs.com.modules.pos.pagos.dto;
import jakarta.validation.constraints.NotNull;
import lombok.Data;

@Data
public class AuthNipDTO {
        @NotNull
    private int id;

    @NotNull
    private String nip;
}
