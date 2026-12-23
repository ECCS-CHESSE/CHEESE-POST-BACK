package eccs.com.modules.pos.ordenproduccion.entity;

import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import lombok.Data;
import org.hibernate.annotations.Immutable;
import org.hibernate.annotations.Subselect;

@Entity
@Immutable
@Subselect("SELECT 1 AS id")
@Data
public class OrdenProduccionPosEntity {
    @Id
    private Long id;
}
