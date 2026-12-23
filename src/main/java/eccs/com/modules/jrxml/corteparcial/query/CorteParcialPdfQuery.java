package eccs.com.modules.jrxml.corteparcial.query;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import eccs.com.modules.jrxml.corteparcial.entity.CorteParcialPdfEntity;

@Repository
public interface CorteParcialPdfQuery extends JpaRepository<CorteParcialPdfEntity, Long> {

    @Query(value = "SELECT CAST(\"pos\".fn_get_pdf_corte_parcial() AS text)", nativeQuery = true)
    String getPdf();
   
    @Query(value = "SELECT CAST(\"pos\".fn_get_pdf_corte_parcial() AS text)", nativeQuery = true)
    String getPdfCorteCerrado();
}
