/*
*   Autore:         Andrea Borsani
*   Data creazione: 23/02/2012
*   Descrizione:    Recupera le informazioni per la stampa in pdf del DDT.
*                   DEVE ESSERE PRESENTE LA CLAUSOLA with sharing AFFINCHE'
*                   IL DDT SIA VISIBILE SOLO A CHI POSSIEDE I PERMESSI
*
*	Classi di test:	Test_Intervento
*
*/
public with sharing class StampaDDT {

    Z_DDT__c ddt;
    
    public	custDDT			cDDT			{get; set;}
    public	List<custPage>	listCustPage	{get; set;}
    public	boolean			isSostAnt		{get; set;}
    
    integer rowPerPage = 30;
    integer rowperPageWithFooter = rowPerPage - 12;
    
    Map<String,DDTCostList__c>  mapDdtCost = DDTCostList__c.getAll();
    
    //07/04/2015:ABorsani: DDT Mixnet
    public boolean isCATMixnet	{get; set;}
    
    public StampaDDT(ApexPages.StandardController stdCtrl){
        
        try{
            
            isCATMixnet = false;
            
            //12/07/2016 - Rotatori - CR-Primetech - Non più logica cablata su PIVA Mixnet ma spostata su TIPO DDT: UPS (Z_TipoDDT__c)
            ddt = [select id,Z_TipoDDT__c,Z_CAT__c, Z_Data__c, Z_Stato__c, Z_CAT__r.Z_Partita_IVA__c, 
            			RecordType.DeveloperName
                   from Z_DDT__C 
                   where id= :stdCtrl.getId()];
            //12/07/2016 - Rotatori - CR-Primetech - Non più logica cablata su PIVA Mixnet ma spostata su TIPO DDT: UPS
            //				isCATMixnet = (ddt.Z_CAT__r.Z_Partita_IVA__c== Cost.PivaMixnet);
			isCATMixnet = (ddt.Z_TipoDDT__c == 'UPS');
            
            cDDT = new custDDT(ddt);
            listCustPage = new List<custPage>();
            
            //In base allo stato recupero 
            // 1) le righe DDT 
            // 2) Gli articoli sostiuiti legati a moduli intervento approvati non associati a DDT 
            Set<String> setStato = new Set<String>{Cost.ArtSost_Stato_DaSpedire, 
                                               Cost.ArtSost_Stato_DaSpedireNoReintegro};
            
            List<Z_Intervento__c>   modList;
            List<Z_RigaDDT__c>      listRigaDDT = new List<Z_RigaDDT__c>();
            Z_RigaDDT__c            tmpRigaDDT;
            
            //11/06/2012:ABorsani: determino il tipo record del DDT
            DDTCost__c ddtCost = DDTCost__c.getInstance();
            isSostAnt = (ddt.RecordType.DeveloperName == ddtCost.RT_SostAnt__c);
        
            
            if(ddt.Z_Stato__c!=Cost.DDT_STAGE_APPROVATO && ddt.Z_Stato__c!=Cost.DDT_STAGE_CHIUSO)
                                       
                    //modList = 
                if(!isSostAnt){
                    for(Z_Intervento__c modInt: [SELECT	Id, Name, Z_DDT__c, Z_Stato__c,
                    										//07/04/2015:ABorsani:aggiunto campi Z_ModuloIntervento__r.Name, Z_ModuloIntervento__r.Z_Garanzia__c
                    										//14/12/2016:ABorsani:aggiunto campo Z_ModuloIntervento__r.Z_SerialNumber__c
                    										//15/03/2019:ABorsani:escludo ricambi per 22013 - ODS gestiti da Primetech
                                                            (SELECT	Id, Z_Smontato__c, Z_Installato__c, Z_NonReintegrabile__c,
                                                                    Z_ModuloIntervento__r.Z_Num_Intervento_Man__c, Z_ModuloIntervento__r.Name,
                                                                    Z_Installato__r.Name, Z_Cod_Installato__c, Z_Quantita__c, Z_Difettosita__c,
                                                                    Z_ModuloIntervento__r.Z_Garanzia__c, Z_ModuloIntervento__r.Z_SerialNumber__c
                                                             FROM	Articoli_sostituiti__r 
                                                             WHERE	Z_Stato__c in :setStato AND
                                                             		isRicambio__c=false
                                                             order by Z_Cod_Installato__c) 
                                                 FROM	Z_Intervento__c
                                                 WHERE	Z_DDT__c = null AND
                                                 		Z_Stato__c = :Cost.ModInt_STAGE_APPROVATO AND
														Z_CAT__c =:ddt.Z_CAT__c
												order by Z_Num_Intervento_Man__c])
                
                        for(Z_ArticoloSostituito__c artSost: modInt.Articoli_sostituiti__r){
                            tmpRigaDDT = new Z_RigaDDT__c(Z_DDT__r = new Z_DDT__c(id = modInt.Z_DDT__c),
                                                          Z_Articolo__r = artSost);     
                            listRigaDDT.add(tmpRigaDDT);
                        }
                }else
                    listRigaDDT = [Select	Z_Articolo__r.Z_Quantita__c, Z_Articolo__r.Z_FormNoReintegro__c, Z_Articolo__r.Z_Cod_Installato__c, 
	                                       	Z_Articolo__c, Z_DDT__c,Z_RigaOrdine__c, 
	                                      	Z_RigaOrdine__r.Z_Quantita__c, Z_RigaOrdine__r.Z_Prodotto__c, Z_RigaOrdine__r.Z_Prodotto__r.Name,
	                                       	Z_RigaOrdine__r.Z_Codice_Prodotto__c, Z_RigaORdine__r.Z_Smontato__c,Z_RigaORdine__r.Z_Smontato__r.Name, 
	                                       	Z_RigaOrdine__r.Z_CodiceSmontato__c,
	                                       	Z_RigaOrdine__r.Z_Ordine__r.Name, Z_RigaOrdine__r.Z_Ordine__r.Z_TicketBlu__c
	                                From	Z_RigaDDT__c
	                                where	Z_DDT__c = :ddt.Id
	                                order by  Z_Articolo__r.Z_ModuloIntervento__r.Z_Num_Intervento_Man__c];
                    

            else
                if(!isSostAnt)
                    for(Z_Intervento__c modInt:[SELECT Id, Name, Z_DDT__c, Z_Stato__c,
					                    				//07/04/2015:ABorsani:aggiunto campi Z_ModuloIntervento__r.Name, Z_ModuloIntervento__r.Z_Garanzia__c
					                    				//14/12/2016:ABorsani:aggiunto campo Z_ModuloIntervento__r.Z_SerialNumber__c
					                    				//15/03/2019:ABorsani:escludo ricambi per 22013 - ODS gestiti da Primetech
					                                    (SELECT Id, Z_Smontato__c, Z_Installato__c, Z_NonReintegrabile__c,
					                                            Z_ModuloIntervento__r.Z_Num_Intervento_Man__c, Z_ModuloIntervento__r.Name,
					                                            Z_Installato__r.Name, Z_Cod_Installato__c, Z_Quantita__c, Z_Difettosita__c,
					                                            Z_ModuloIntervento__r.Z_Garanzia__c, Z_ModuloIntervento__r.Z_SerialNumber__c
					                                     FROM	Articoli_sostituiti__r 
					                                     WHERE	Z_Stato__c in :setStato AND
					                                     		isRicambio__c=false
					                                     order by Z_Cod_Installato__c) 
						                         FROM	Z_Intervento__c
						                         WHERE	Z_DDT__c = :ddt.Id
						                         order by Z_Num_Intervento_Man__c])
						                    for(Z_ArticoloSostituito__c artSost: modInt.Articoli_sostituiti__r){
						                            tmpRigaDDT = new Z_RigaDDT__c(Z_DDT__r = new Z_DDT__c(id = modInt.Z_DDT__c),
						                                                          Z_Articolo__r = artSost);     
						                            listRigaDDT.add(tmpRigaDDT);
						                        }
                else
	                listRigaDDT = [Select	Z_Articolo__r.Z_Quantita__c, Z_Articolo__r.Z_FormNoReintegro__c, Z_Articolo__r.Z_Cod_Installato__c, 
											Z_Articolo__c, Z_DDT__c,Z_RigaOrdine__c,
	                                       	Z_RigaOrdine__r.Z_Quantita__c, Z_RigaOrdine__r.Z_Prodotto__c, Z_RigaOrdine__r.Z_Prodotto__r.Name,
	                                       	Z_RigaOrdine__r.Z_Codice_Prodotto__c, Z_RigaOrdine__r.Z_Ordine__r.Name,
	                                       	Z_RigaOrdine__r.Z_Ordine__r.Z_TicketBlu__c, Z_RigaORdine__r.Z_Smontato__c, 
	                                       	Z_RigaORdine__r.Z_Smontato__r.Name, Z_RigaOrdine__r.Z_CodiceSmontato__c
	                                From	Z_RigaDDT__c
	                                where	Z_DDT__c = :ddt.Id
	                                order by  Z_Articolo__r.Z_ModuloIntervento__r.Z_Num_Intervento_Man__c];

            if(!listRigaDDT.isEmpty()){
            	
                boolean isFirst =	true;
                integer i		=	0;
                
                List<Z_RigaDDT__c> righeList;
                custPage tmpCustPage;
                Z_ArticoloSostituito__c artSost;
                
                //Scorro le righe del DDT che possono avere riferimenti su articoli sostituiti o righe ordine
                for(Z_RigaDDT__c rigaDDT: listRigaDDT){
                    
                    artSost = rigaDDT.Z_Articolo__r;
                    if(!isFirst)
                        if(Math.mod(i,rowPerPage)==0){  //Prima riga della nuova pagina
                            tmpCustPage = new custPage(new custRigaDDT(rigaDDT, artSost!=null? 
                                                                                    mapDdtCost.get(artSost.Z_Difettosita__c):
                                                                                    null)
                                                    );
                                                    
                            listCustPage.add(tmpCustPage);
                        }
                        else{
                            tmpCustPage.addRigaDDT(new custRigaDDT(rigaDDT, artSost!=null?
                                                                                    mapDdtCost.get(artSost.Z_Difettosita__c):
                                                                                    null)
                                                    );  //Riga della pagina attuale
                        }
                    else{
                            //Prima riga in assoulto
                        isFirst = false;
                        tmpCustPage = new custPage(new custRigaDDT(rigaDDT, artSost!=null?
                                                                                mapDdtCost.get(artSost.Z_Difettosita__c):
                                                                                null)
                                                    );
                                                    
                        listCustPage.add(tmpCustPage);
                        
                    } //else di if(!isFirst)
                    
                    i++;
    
                } //for(Z_RigaDDT__c rigaDDT: listRigaDDT)
                
                if(tmpCustPage!=null){
                        
                        //Verifico se il pedice riesce ad essere contenuto nella pagina
                        integer totalRows = tmpCustPage.listCustRigaDDT.size();
                        if(totalRows> rowperPageWithFooter ){
                            
                            tmpCustPage.isLast = false;
                            
                            //Aggiungo una nuova pagina vuota
                            tmpCustPage = new custPage(null);
                            tmpCustPage.isLast= true;
                            listCustPage.add(tmpCustPage);
                            
                        }else
                            tmpCustPage.isLast= true;
                    } //if(tmpCustPage!=null)
                
            } //if(!listRigaDDT.isEmpty())
                        
        }catch(Exception e){
            SystemMessage.controllerError('StampaDDT', e);
        }
        
    }
    
    public class custDDT{
        
        public String dDate {get{return ddt!=null && ddt.Z_Data__c!=null?
                                        ddt.Z_Data__c.format():'';} set;}
        Z_DDT__c ddt;
        
        public custDDT(Z_DDT__c ddt){
            this.ddt = ddt;
        }
    }
    
    public class custRigaDDT{
        
        public Z_RigaDDT__c     rigaDDT {get; set;}
        public String           stato   {get; set;}
        
        public String   descriz 	{get; set;}
        public String   sQta    	{get; set;}
        public String   sCodArt 	{get; set;}
        public String   sNumInt 	{get; set;}
        public String   sNumIntAuto {get; set;}
        public String   sNonReint   {get; set;}
        
        //14/12/2016:ABorsani:aggiunto campo
        public String	serNumb		{get; set;}
        
        
        public custRigaDDT(Z_RigaDDT__c rigaDDT, DDTCostList__c ddtCost){
            this.rigaDDT = rigaDDT;
            
            if(ddtCost!=null)
                this.stato= ddtCost.StatoBreve__c;
                
                
            if(rigaDDT!=null){
                
                Z_ArticoloSostituito__c artSost = rigaDDT.Z_Articolo__r;
                //Riga DDT relativa ad un articolo sostituito
                if(artSost!=null){
                    
                    descriz 	=  (artSost.Z_Installato__r.Name!= null && artSost.Z_Installato__r.Name.length()>40)?
                                    artSost.Z_Installato__r.Name.subString(0,40): artSost.Z_Installato__r.Name;
                    
                    sQta 		= artSost.Z_Quantita__c!=null? artSost.Z_Quantita__c.format():'';
                    
                    sCodArt 	= artSost.Z_Cod_Installato__c!=null && artSost.Z_Cod_Installato__c.length()>15?
                                     artSost.Z_Cod_Installato__c.substring(0,15): artSost.Z_Cod_Installato__c;
                                     
                    sNumInt 	= (artSost.Z_ModuloIntervento__r.Z_Num_Intervento_Man__c!=null && 
                              		artSost.Z_ModuloIntervento__r.Z_Num_Intervento_Man__c.length()>12)?
                                    	artSost.Z_ModuloIntervento__r.Z_Num_Intervento_Man__c.substring(0,12) : 
                                    	artSost.Z_ModuloIntervento__r.Z_Num_Intervento_Man__c;
                     
                    sNumIntAuto = artSost.Z_ModuloIntervento__r.Name;
                                    
                    sNonReint 	= artSost.Z_NonReintegrabile__c!=null?
                                     (artSost.Z_NonReintegrabile__c? 'Sì':'No'): '';
                       
                    this.stato 	= (artSost.Z_ModuloIntervento__r.Z_Garanzia__c=='Garanzia'? 'Sì' : 'No');
                    
                    //14/12/2016:ABorsani:aggiunta istruzione
                    serNumb		= artSost.Z_ModuloIntervento__r.Z_SerialNumber__c;
                } //if(artSost!=null)
                
                Z_RigaOrdine__c rigaOrd = rigaDDT.Z_RigaOrdine__r;
                //Riga DDT relativa ad un ordine di sostituzione anticipata
                if(rigaOrd!=null){
                    
                    if(rigaOrd.Z_Smontato__c==null)
                        descriz = rigaOrd.Z_Prodotto__r.Name!=null && rigaOrd.Z_Prodotto__r.Name.length()>40?
                                        rigaOrd.Z_Prodotto__r.Name.substring(0,40) : rigaOrd.Z_Prodotto__r.Name;
                    else
                        descriz = rigaOrd.Z_Smontato__r.Name!=null && rigaOrd.Z_Smontato__r.Name.length()>40?
                                        rigaOrd.Z_Smontato__r.Name.substring(0,40) : rigaOrd.Z_Smontato__r.Name;
                    
                    sQta = rigaOrd.Z_Quantita__c!=null? rigaOrd.Z_Quantita__c.format():'';
                    
                    if(rigaOrd.Z_Smontato__c==null)
                        sCodArt = rigaOrd.Z_Codice_Prodotto__c!=null && rigaOrd.Z_Codice_Prodotto__c.length()>15?
                                  rigaOrd.Z_Codice_Prodotto__c.substring(0,15): rigaOrd.Z_Codice_Prodotto__c;
                    else
                        sCodArt = rigaOrd.Z_CodiceSmontato__c!=null && rigaOrd.Z_CodiceSmontato__c.length()>15?
                                  rigaOrd.Z_CodiceSmontato__c.substring(0,15): rigaOrd.Z_CodiceSmontato__c;
                    
                    sNumInt = rigaOrd.Z_Ordine__r.Name;
                    
                    sNonReint = 'Sì';
                    
                    this.stato = rigaOrd.Z_Ordine__r.Z_TicketBlu__c?'Sì':'No';
                } //if(rigaOrd!=null)
                
            } //if(rigaDDT!=null)
                
        }
    }
    
    public class custPage{
        
        public List<custRigaDDT> listCustRigaDDT    {get; set;}
        
        public boolean showTable {get{return listCustRigaDDT!=null && !listCustRigaDDT.isEmpty()? 
                                              true: false;}}
        
        //Indica se la pagina sia l'ultima per gestire il salto
        public boolean isLast   {get; set;} 
        
        public custPage(custRigaDDT cRigaDDT){
            
            if(cRigaDDT!=null)
                listCustRigaDDT = new List<custRigaDDT>{cRigaDDT};
        }
        
        public void addRigaDDT(custRigaDDT cRigaDDT){
            listCustRigaDDT.add(cRigaDDT);
        }
    }
    
}