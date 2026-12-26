package eccs.com.modules.jrxml.ticket.query;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import eccs.com.modules.jrxml.ticket.entity.TicketPdfEntity;

@Repository
public interface TicketQuery extends JpaRepository<TicketPdfEntity, Long> {

    @Query(value = "SELECT CAST(\"pos\".fn_get_pdf_ticket() AS text)", nativeQuery = true)
    String getPdf();

    @Query(value = "SELECT CAST(\"pos\".fn_get_pdf_cocina() AS text)", nativeQuery = true)
    String getPdfCocina();
}
