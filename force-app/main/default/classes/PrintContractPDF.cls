/**
*	Autore:			Ettore Scudo
*	Data creazione:	-
*	Descrizione:	utilizzata per generazione PDF contratto da web service e-Commerce
*
*	Classi di test:	Test_PrintContractPDF
*
**/
public class PrintContractPDF {
	
    Id idContratto;
    Id idCodiceContratto;
    
    public	Contract	contratto		{get; set;}
    
    public	Boolean	messaInServizio		{get; set;}
    public	Boolean	showHeader			{get; set;}
    public	Boolean	showFooter			{get; set;}
    public	Boolean	gridView			{get; set;}
    
    public	String	tipoServizio		{get; set;}
    public	String	tipoContratto		{get; set;}
    public	String	codiceProdotto		{get; set;}

    //30102019 25510 - aggiornamento contratti da sito attivazione
    public	String	dettaglioServizio	{get; set;}
    //

    public	String	Header;
    public	String	dataAcquisto		{get; set;}
    public	String	dataInstallazione	{get; set;}
    
    //16/09/2019:ABorsani:aggiunta per 25510 - aggiornamento contratti da sito attivazione
    public	String	refContratto		{get; set;}
    public	String	refEmail			{get; set;}
    public	String	refTel				{get; set;}
    //
    
    public	Info_Contratto_PDF__mdt	infoContratto	{get; set;}
    
    public PrintContractPDF() {
    	
    	Map<String, String>	mapParams = ApexPages.currentPage().getParameters();
    	
        idCodiceContratto	=	mapParams.get('codContrattoId');
        idContratto			=	mapParams.get('contrId');
        
        codiceProdotto	= '';
        tipoContratto	= '';
        tipoServizio	= '';
        dettaglioServizio	= '';

        messaInServizio = false;
        showHeader		= false;
        showFooter		= false;
        gridView		= true;
        
        init();
    }
    
    void init() {
    	
        if (idContratto != null) {
        	
        	//16/09/2019:ABorsani:aggiunto campi Z_Referente_Contratto__c, Z_Referente_Email__c,  per 25510 - aggiornamento contratti da sito attivazione
            contratto = [
                    SELECT Id, Name, Z_Impianto__c,Z_Codice_Articolo_BT__c, Description, StartDate, Z_CodContrTipoContr__c,
                            Z_Data_Scadenza__c, Status, Z_Prodotto__r.Name, Z_Localita_Impianto__c, Z_Provincia_Impianto__c,
                            Z_CAP_Impianto__c, Z_Nazione_Impianto__c, Z_Indirizzo_Impianto__c, Z_CAP_Proprietario__c,
                            Z_Indirizzo_Proprietario__c, Z_Localita_Proprietario__c, Z_Provincia_Proprietario__c, Z_Impianto__r.Name,
                            Z_Ragione_Sociale_Proprietario__c, Z_Prodotto__c, Z_Prodotto__r.ProductCode, Z_Impianto__r.SerialNumber,
                            Z_Impianto__r.InstallDate, Z_Impianto__r.PurchaseDate, Z_Codice_Prodotto__c, Z_Codice_Prodotto__r.Name,
                            Z_Codice_Prodotto__r.ProductCode, Z_Data_Acquisto__c, Z_Serial_Number_UM__c, Z_Referente_Contratto__c,
                            Z_Referente_Email__c, Z_Referente_Tel__c
                    FROM	Contract
                    WHERE	Id = :idContratto
            ];
            
            System.debug('§§§°°contratto: ' + contratto);
            if (contratto != null) {
            	
            	//16/09/2019:ABorsani:aggiunto campo Z_Referente_Contratto__c per 25510 - aggiornamento contratti da sito attivazione
            	refContratto	=	(String.isNotBlank(contratto.Z_Referente_Contratto__c)?contratto.Z_Referente_Contratto__c.trim():null);
            	refEmail		=	(String.isNotBlank(contratto.Z_Referente_Email__c)?contratto.Z_Referente_Email__c.trim():null);
            	refTel			=	(String.isNotBlank(contratto.Z_Referente_Tel__c)?contratto.Z_Referente_Tel__c.trim():null);
            	//
            	
                if (contratto.Z_Codice_Prodotto__c != null && contratto.Z_Codice_Prodotto__r.ProductCode != null) {
                    codiceProdotto = contratto.Z_Codice_Prodotto__r.ProductCode;
                }
                
                if(idCodiceContratto!=null) {
                	
                    Z_CodiciContratto__c codContratto = [SELECT Id, Z_TipoContratto__c, Z_TipoServizio__c, Z_Richiesta__r.Z_DettServizi__c
														FROM	Z_CodiciContratto__c
														WHERE	Id = :idCodiceContratto];
                                                            
                    if (codContratto.Z_TipoServizio__c != null) {
                    	
                        tipoServizio = codContratto.Z_TipoServizio__c;
                        System.debug('§§§°°codContratto.Z_TipoServizio__c: ' + codContratto.Z_TipoServizio__c);
                    }
                    
                    if (codContratto.Z_TipoContratto__c != null) {
                    	
                        tipoContratto = codContratto.Z_TipoContratto__c;
                        System.debug('§§§°°codContratto.Z_TipoContratto__c: ' + codContratto.Z_TipoContratto__c);
                    }

                    if (codContratto.Z_Richiesta__r.Z_DettServizi__c != null) {
                        dettaglioServizio = codContratto.Z_Richiesta__r.Z_DettServizi__c;
                        System.debug('§§§°°codContratto.Z_Richiesta__r.Z_DettServizi__c: ' + codContratto.Z_Richiesta__r.Z_DettServizi__c);
                    }
                    
                    if (tipoContratto == Cost.tipoContratto31) {
                        messaInServizio = true;
                    }
                    
                    if (tipoContratto == '11' && tipoServizio == '21') {
                        gridView = false;
                    }
                    
                }
                
                if (contratto.Z_Data_Acquisto__c != null) {
                	
                    dataAcquisto =	contratto.Z_Data_Acquisto__c.day() + '/' + 
                    				contratto.Z_Data_Acquisto__c.month() + '/' +
                    				contratto.Z_Data_Acquisto__c.year();
                }
                
                if (contratto.Z_Impianto__r.InstallDate != null) {
                	
                    dataInstallazione = contratto.Z_Impianto__r.InstallDate.day() + '/' +
                    					contratto.Z_Impianto__r.InstallDate.month() + '/' +
                    					contratto.Z_Impianto__r.InstallDate.year();
                }
            }
            
            System.debug('§§§codiceProdotto: ' + codiceProdotto);
            System.debug('§§§dettaglioServizio: ' + dettaglioServizio);
            System.debug('§§§tipoContratto: ' + tipoContratto);
            System.debug('§§§tipoServizio: ' + tipoServizio);
            System.debug('§§§messaInServizio: ' + messaInServizio);
            
            if (!String.isBlank(tipoServizio) && !String.isBlank(tipoContratto)) {
            	
                List<Info_Contratto_PDF__mdt> infoContrattoList = [
                        SELECT	Z_CodProdotto__c, Id, DeveloperName, Z_Condizioni__c, Z_Footer__c, Z_Header__c,
								Z_TestoFInale__c, Z_Titolo__c
                        FROM Info_Contratto_PDF__mdt
                        WHERE	Z_TipoServizio__c = :tipoServizio AND
                        		Z_TipoContratto__c = :tipoContratto AND
                        		(Z_CodProdotto__c = :codiceProdotto OR Z_CodProdotto__c = '') AND
                                (Z_DettaglioServizio__c = :dettaglioServizio OR Z_DettaglioServizio__c = '')
                        ORDER BY Z_CodProdotto__c NULLS LAST, Z_DettaglioServizio__c NULLS LAST
                ];
                
                if (!infoContrattoList.isEmpty()) {
                	
                    System.debug('§§§infoContrattoList: ' + infoContrattoList);
                    infoContratto = infoContrattoList[0];
                    
                    System.debug('§§§infoContratto: ' + infoContratto);
                    
                    if (String.isNotBlank(infoContratto.Z_Header__c)) {
                    	
                        showHeader = true;
                    }
                    
                    if (String.isNotBlank(infoContratto.Z_Footer__c)) {
                    	
                        showFooter = true;
                    }
                    
                }
            }
        }
    }
    
    public String getHeader() {
    	
        return Cost.images + infoContratto.Z_Header__c;
    }
    
    public String getFooter() {
    	
        return Cost.images + infoContratto.Z_Footer__c;
    }
    
    public String getcondizContr() {

        System.debug('§§§infoContratto2: ' + infoContratto);

        List<Document> listDoc = [
                SELECT	Body, CreatedDate
                FROM	Document
                WHERE	DeveloperName = :infoContratto.Z_Condizioni__c
                ORDER BY CreatedDate DESC
                LIMIT 1
        ];

        System.debug('°°°doc: ' + listDoc);

        if (listDoc.isEmpty()) {
        	
            return '';
        } else {

            Blob bodyBlob = listDoc[0].Body;
            String strHTML = bodyBlob.toString();

            if (strHTML.containsIgnoreCase('{_qrcdoceimage_}')) {

                StaticResource static_resource = [
                        SELECT	Id, SystemModstamp, Name
                        FROM	StaticResource
                        WHERE	Name = 'ImagesPdfContratti'
                        LIMIT 1
                ];
                
                String url_file_ref = '/resource/'
                        + String.valueOf(((Datetime) static_resource.get('SystemModStamp')).getTime())
                        + '/'
                        + static_resource.get('Name')
                        + '/images/qrCode.jpg';

                String imgUrl = '<img src="/' + url_file_ref + '" width="70" />';
                //  String res_json_body = file_ref.getContent().toString();
                strHTML = strHTML.replace('{_qrcdoceimage_}', imgUrl);
            }

            return strHTML;
        }
    }
}