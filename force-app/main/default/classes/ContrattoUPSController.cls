/**
*	Autore:			Santi Anastasi
*	Data creazione: 08/10/2015
*	Descrizione:	Genera il contratto sotto forma di file pdf
*
**/
public class ContrattoUPSController {
	
	private final Contract con;
	
	public ContrattoUPSController(ApexPages.StandardController stdController) {
		this.con = (Contract)stdController.getRecord();
		String filename = this.con.name + '.pdf';
		Apexpages.currentPage().getHeaders().put('content-disposition', 'attachment; filename='+filename);
	}
	
	/*
	public void saveAttachment() {
		
		PageReference pdfPage = new PageReference('/apex/ContrattoUPSforAttachment?id='+this.con.id);
        Blob pdfBlob = pdfPage.getContent();
        							  
        Attachment pdfFile = new Attachment(OwnerId = UserInfo.getUserId(),
											ParentId = this.con.id, 
											IsPrivate = false,
											Body = pdfBlob,
											Name = this.con.name + '.pdf');							  
        							  
        insert pdfFile ;
	}
	*/
	
}