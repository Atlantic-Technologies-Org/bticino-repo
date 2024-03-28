/**
*
* Autore:       Carmine Barbuto
* Data:         06/07/2011
* Descrizione:  Classe per gestire la vista delle fatture del CAT.
*               Visualizza di default le fatture degli ultimi 12 mesi
*               Possibilità di recercare le altre con filtri picklist.
*     
**/
public with sharing class FatturaCATController {
    
    // LISTE
    public List<Z_FatturaMensileCAT__c>     myfatture   {get; set;} 
    
    public User     catUser;
    
    public String   annoDa      {get; set;}
    public String   annoA       {get; set;}
    public String   meseDa      {get; set;}
    public String   meseA       {get; set;}
    
    public Z_FatturaMensileCAT__c   preFatt                 {get;set;}
    private List<Z_RigheFatturaCAT__c> listRigheFatt;
    public List<CustomListRigaPreFatt> listCustRigaFatt     {get;set;}
    public String sImportoTotale                        {get{return importoTotale==null?
                                                                      StringUtilities.formatDecimali(0)
                                                                      :StringUtilities.formatDecimali(importoTotale);}set;}
    private double importoTotale;
    private double spesaTotale;
    private double totale;
    public String dtToday                                   {get{return Date.today().format();}}
    
    //public String sTotale                             {get{return totale==null?
    //                                                                StringUtilities.formatDecimali(0)
    //                                                                :StringUtilities.formatDecimali(totale);}set;}
    
    public static integer  totRowsPage                    = 47;
    public static integer  totRowsHeaderPage              = 4;
    public static integer  totRowsHeader                  = 1;
    public static integer  totHeaderContoAdmin            = 3;
    public static integer  totPrefatturaRow               = 1;
    public static integer  totFooterSingleContoAdmin      = 3;
    public static integer  totFooterAllContiAdmin         = 2;
    public static integer  totFooterTotalSingleContoAdmin = 2;
    public static integer  totFooter = 3;
    public List<CustomRowPage> listCustomRowPage {get;set;}
    
    //16/02/2017:ABorsani:estrazione ODL legati ai conti amministrativi
    static Map<String, Z_ODL__c> mapContAmmOdl = new Map<String, Z_ODL__c>();
    
    public FatturaCATController(){
    	  
        DateTime oggi = DateTime.now();
        String codiceInit = oggi.format('yyyy')+oggi.format('MM');
        annoDa  = oggi.format('yyyy');
        annoA   = oggi.format('yyyy');
        meseDa  = oggi.format('MM');
        meseA   = oggi.format('MM');
        
        catUser = [SELECT AccountId FROM User WHERE Id =:Userinfo.getUserId()];
        
        //20/01/2012 Lcoccia aggiunti campi per gestione differenziata importi
        myfatture = [SELECT Id, Name, Z_CAT__c, Z_ModuliNum__c,Z_Stato__c, Z_ImportoTotale__c, Z_Spesa__c, Z_Mod_Amministrativi__c, Z_Importo_Inter_Spese__c
                     FROM Z_FatturaMensileCAT__c 
                     WHERE Z_CAT__c =: catUser.AccountId AND Z_Stato__c <> :Cost.FatMensCat_STAGE_Aperta AND Z_Periodo__r.Z_CodicePeriodo__c <=:codiceInit limit 12];    
    }
    
    //***************Costruttore per la stampa della prefattura mensile in PDF *******************
    public FatturaCATController(ApexPages.StandardController sc){
        
        try{
        	
            //20/01/2012 Lcoccia aggiunti campi per gestione differenziata importi
            //13/03/2012:ABorsani: aggiunto campo Z_Cat__c,Z_Stato__c
            //16/02/2017:ABorsani:aggiunti campi Z_Periodo__r.Z_Mese__c, Z_Periodo__r.Z_Anno__c
            preFatt = [select id,Z_ModuliNum__c,Z_Cat__c,Z_Cat__r.Name,Z_ImportoTotale__c, Z_Spesa__c, Z_Mod_Amministrativi__c,
            				Z_Importo_Inter_Spese__c, Z_Stato__c, Z_Periodo__r.Z_Mese__c, Z_Periodo__r.Z_Anno__c
            		   from Z_FatturaMensileCAT__c
            		   where id= :sc.getId()];
            
            listCustomRowPage = new List<CustomRowPage>();
            CustomRowPage crp;
            
            //16/02/2017:ABorsani:estrazione mese e anno
            String 	mese = preFatt.Z_Periodo__r.Z_Mese__c,
            		anno = preFatt.Z_Periodo__r.Z_Anno__c;
            //
            
            importoTotale = preFatt.Z_Importo_Inter_Spese__c;
            //totale = importoTotale;
            /*importoTotale = preFatt.Z_ImportoTotale__c;
            spesaTotale = preFatt.Z_Spesa__c;
            
            totale = ((preFatt.Z_ImportoTotale__c==null)? 0 : preFatt.Z_ImportoTotale__c)+
                     ((preFatt.Z_Spesa__c==null)? 0 : preFatt.Z_Spesa__c);
            */
            
            //20/01/2012 Lcoccia aggiunti campi per gestione differenziata importi
            //13/03/2012:ABorsani: aggiunto campo Z_ModuloIntervento__r.Name e Z_ModuloIntervento__r.RecordType.DeveloperName
            //					   per stampare il numero per gli interventi amministrativi
            //07/03/2017:ABorsani:aggiunto campo Z_ModuloIntervento__r.Z_ContoAmministrativoId__r.Name
            listRigheFatt = [SELECT Z_ModuloIntervento__r.Z_Importo__c, 
                                    Z_ModuloIntervento__r.Z_ImportoCAT__c, Z_ModuloIntervento__r.Z_DataIntervento__c,
                                    Z_ModuloIntervento__r.Name, Z_ModuloIntervento__r.RecordType.DeveloperName,
                                    Z_ModuloIntervento__r.Z_Num_Intervento_Man__c, Z_ModuloIntervento__c,Z_ModuloIntervento__r.Z_ContoAmministrativo__c, 
                                    Z_ImportoIntervento__c, Z_FatturaMensileCAT__c, Id, 
                                    Z_Importo_ModAmm__c, Z_Importo_Tot__c, Z_TotaleInterventi__c, Z_Spese_Int__c,
                                    Z_FatturaMensileCAT__r.Z_Periodo__r.Z_Mese__c, Z_FatturaMensileCAT__r.Z_Periodo__r.Z_Anno__c,
                                    Z_ModuloIntervento__r.Z_ContoAmministrativoId__r.Name
                             FROM Z_RigheFatturaCAT__c
                             WHERE Z_FatturaMensileCAT__c= :preFatt.Id
                             ORDER BY Z_ModuloIntervento__r.Z_ContoAmministrativo__c, Z_ModuloIntervento__r.Z_DataIntervento__c];
            
            //16/02/2017:ABorsani:scorrimento righe fattura per individuare l'ODL tramite conto amministrativo
            Set<String> setContAmm = new Set<String>();
            String key;
            for(Z_RigheFatturaCAT__c rfCat: listRigheFatt){
            	
            	key = String.isNotBlank(rfCat.Z_ModuloIntervento__r.Z_ContoAmministrativoId__r.Name)?
            			rfCat.Z_ModuloIntervento__r.Z_ContoAmministrativoId__r.Name: rfCat.Z_ModuloIntervento__r.Z_ContoAmministrativo__c;
            			
            	if(String.isNotBlank(key))
            		setContAmm.add(key);
            }//
			
            //16/02/2017:ABorsani:estrazione ODL legati ai conti amministrativi
            mapContAmmOdl.clear();
            List<String> listContAmmName = new List<String>(setContAmm);
            
            for(Z_ODL__c odl:  [select id, Z_NumeroOrdine__c, Z_ContoAmmName__c
            				from Z_ODL__c
            				where Z_Cat__c=: preFatt.Z_Cat__c and
            						Z_Anno__c= :anno and
            						Z_Mese__c=:mese and
            						 Z_ContoAmmName__c in :setContAmm])
            	//***** N.B. Anche se esistono più conti amministrativi con lo stesso nome, è sufficiente il nome nella stampa
            	mapContAmmOdl.put(odl.Z_ContoAmmName__c.toLowerCase(), odl);
            //
            
            Map<String,CustomListRigaPreFatt> mapContoListRigaFatt = new Map<String,CustomListRigaPreFatt>();
            CustomListRigaPreFatt custListRigaPreFatt, lastCustListRigaPreFatt ;
            listCustRigaFatt = new List<CustomListRigaPreFatt>();
            
            integer totalRows = 0;
            
            //Mostro l'intestazione della pagina
            crp = new CustomRowPage(false, true, false, false, false, false, false, false, false, null, null);
            listCustomRowPage.add(crp);     
            
            if(!listRigheFatt.isEmpty()){
                totalRows += totRowsHeaderPage;
                //Mostro l'intestazione della tabella
                crp = new CustomRowPage(false, false, true, false, false, false, false, false, false, null, null);
                listCustomRowPage.add(crp);
                totalRows += totRowsHeader;
            }
            
            boolean breakPage = false;
            boolean isFirstContoAdmin = true;
            
            //Scorrimento conti amministrativi
            for(Z_RigheFatturaCAT__c riga :listRigheFatt){
                
                if(!mapContoListRigaFatt.containsKey(riga.Z_ModuloIntervento__r.Z_ContoAmministrativo__c))
                {   //Conto nuovo
                    
                    custListRigaPreFatt = new CustomListRigaPreFatt(riga);
                    listCustRigaFatt.add(custListRigaPreFatt);
                    mapContoListRigaFatt.put(riga.Z_ModuloIntervento__r.Z_ContoAmministrativo__c, custListRigaPreFatt);
                    
                    //Effettuo il controllo sul totale del singolo conto amministrativo
                    if(!isFirstContoAdmin){
                        
                        //Determino l'eventuale salto di pagina
                        breakPage = totalRows + totFooterSingleContoAdmin <= totRowsPage ? false: true;
                        //Se non ho superato la soglia, incremento il totale, altrimenti riparto considerando
                        //le righe attuali
                        totalRows = !breakPage? totalRows + totFooterSingleContoAdmin : totFooterSingleContoAdmin ;
                        
                        //Aggiungo l'intestazione della tabella in caso di salto del conto amministrativo PRECEDENTE
                        if(breakPage)
                            totalRows = addPageHeader(listCustomRowPage, true, totalRows, lastCustListRigaPreFatt);
                        
                        //Mostro il totale del singolo conto amministrativo PRECEDENTE
                        crp = new CustomRowPage(false, false, false, false, false, true, false, false, false, lastCustListRigaPreFatt ,null);
                        listCustomRowPage.add(crp);

                        //Salvo il riferimento al conto amministrativo precedente
                        //da utilizzare per stampare il totale
                        lastCustListRigaPreFatt = custListRigaPreFatt;
                        
                    }else{
                        
                        isFirstContoAdmin = false;
                        //Salvo il riferimento al conto amministrativo precedente
                        //da utilizzare per stampare il totale
                        lastCustListRigaPreFatt = custListRigaPreFatt;
                    }
                    //Determino l'eventuale salto di pagina
                    breakPage = totalRows + totHeaderContoAdmin <= totRowsPage ? false: true;
                    //Se non ho superato la soglia, incremento il totale, altrimenti riparto considerando
                    //le righe attuali
                    totalRows = !breakPage? totalRows + totHeaderContoAdmin : totHeaderContoAdmin ;
                    
                    //Aggiungo l'intestazione della tabella in caso di salto
                    if(breakPage)
                        totalRows = addPageHeader(listCustomRowPage, true, totalRows, custListRigaPreFatt);
                    
                    //Mostro l'intestazione del conto amministrativo
                    crp = new CustomRowPage(false, false, false, true, false, false, false, false, false, custListRigaPreFatt, null);
                    listCustomRowPage.add(crp);
                    
                    //Determino l'eventuale salto di pagina
                    breakPage = totalRows + totPrefatturaRow <= totRowsPage ? false: true;
                    //Se non ho superato la soglia, incremento il totale, altrimenti riparto considerando
                    //le righe attuali
                    totalRows = !breakPage? totalRows + totPrefatturaRow : totPrefatturaRow ;
                    
                    //Aggiungo l'intestazione della tabella in caso di salto
                    if(breakPage)
                        totalRows = addPageHeader(listCustomRowPage, true, totalRows, custListRigaPreFatt);
                        
                    //Mostro la riga della prefattura CAT
                    crp = new CustomRowPage(false, false, false, false, true, false, false, false, false, null, new CustomRigaPreFatt(riga));
                    listCustomRowPage.add(crp);
                    
                } //if(!mapContoListRigaFatt.containsKey
                else
                {   //Conto esistente
                    
                    custListRigaPreFatt = mapContoListRigaFatt.get(riga.Z_ModuloIntervento__r.Z_ContoAmministrativo__c);
                    custListRigaPreFatt.add(riga);
                    
                    //Determino l'eventuale salto di pagina
                    breakPage = totalRows + totPrefatturaRow <= totRowsPage ? false: true;
                    //Se non ho superato la soglia, incremento il totale, altrimenti riparto considerando
                    //le righe attuali
                    totalRows = !breakPage? totalRows + totPrefatturaRow : totPrefatturaRow ;
                    
                    //Aggiungo l'intestazione della tabella in caso di salto
                    if(breakPage)
                        totalRows = addPageHeader(listCustomRowPage, true, totalRows, custListRigaPreFatt);
                    
                    //Mostro la riga della prefattura CAT
                    //crp = new CustomRowPage(breakPage, false, false, false, true, false, false, false, false);
                    crp = new CustomRowPage(false, false, false, false, true, false, false, false, false, null, new CustomRigaPreFatt(riga));
                    listCustomRowPage.add(crp);
                }
            } //for(Z_RigheFatturaCAT__c riga :listRigheFatt)
            
            //Determino l'eventuale salto di pagina
            breakPage = totalRows + totFooterSingleContoAdmin <= totRowsPage ? false: true;
            //Se non ho superato la soglia, incremento il totale, altrimenti riparto considerando
            //le righe attuali
            totalRows = !breakPage? totalRows + totFooterSingleContoAdmin : totFooterSingleContoAdmin ;
            
            //Aggiungo l'intestazione della tabella in caso di salto
            if(breakPage)
                totalRows = addPageHeader(listCustomRowPage, false, totalRows, null);
                        
            //Mostro il totale per singolo conto amministrativo
            crp = new CustomRowPage(false, false, false, false, false, true, false, false, false, custListRigaPreFatt, null);
            listCustomRowPage.add(crp);
            
            //Determino l'eventuale salto di pagina
            breakPage = totalRows + totFooterAllContiAdmin <= totRowsPage ? false: true;
            //Se non ho superato la soglia, incremento il totale, altrimenti riparto considerando
            //le righe attuali
            totalRows = !breakPage? totalRows + totFooterAllContiAdmin : totFooterAllContiAdmin ;
            
            if(breakPage)
                totalRows = addPageHeader(listCustomRowPage, false, totalRows, null);
                
            //Mostro il totale dei conti amministrativi inclusi sulla prefattura mensile
            crp = new CustomRowPage(false, false, false, false, false, false, true, false, false, custListRigaPreFatt, null);
            listCustomRowPage.add(crp);
            
            
            //Scorro i conti amministrativi
            for(CustomListRigaPreFatt clrf :listCustRigaFatt){
                
                //Determino l'eventuale salto di pagina
                breakPage = totalRows + totFooterTotalSingleContoAdmin <= totRowsPage ? false: true;
                //Se non ho superato la soglia, incremento il totale, altrimenti riparto considerando
                //le righe attuali
                totalRows = !breakPage? totalRows + totFooterTotalSingleContoAdmin : totFooterTotalSingleContoAdmin ;
                
                //Aggiungo l'intestazione della tabella in caso di salto
                if(breakPage)
                    totalRows = addPageHeader(listCustomRowPage, false, totalRows, null);
                
                //Mostro il totale della pagina
                crp = new CustomRowPage(false, false, false, false, false, false, false, true, false, clrf ,null);
                listCustomRowPage.add(crp);
            }
            
            
            //Determino l'eventuale salto di pagina
            breakPage = totalRows + totFooter <= totRowsPage ? false: true;
            //Se non ho superato la soglia, incremento il totale, altrimenti riparto considerando
            //le righe attuali
            totalRows = !breakPage? totalRows + totFooter : totFooter ;
            
            //Aggiungo l'intestazione della tabella in caso di salto
            if(breakPage)
                totalRows = addPageHeader(listCustomRowPage, false, totalRows, null);
            
            //Mostro il totale della pagina
            crp = new CustomRowPage(false, false, false, false, false, false, false, false, true, null, null);
            listCustomRowPage.add(crp);
                 
        }catch(Exception e){
        	
            SystemMessage.messageError(e);
        }

    }
    
    //Aggiunge nella stampa l'intestazione della pagina ed eventualmente
    //anche l'intestazione della tabella
    private integer addPageHeader(List<CustomRowPage> listCustomRowPage, boolean addTableHeader, integer totalRows, 
                    CustomListRigaPreFatt custListRigaPreFatt){
        
        CustomRowPage crp = new CustomRowPage(true, true, false, false, false, false, false, false, false, null, null);
        listCustomRowPage.add(crp);
        totalRows += totRowsHeaderPage;
        
        if(addTableHeader){
            //Mostro l'intestazione della tabella
            crp = new CustomRowPage(false, false, true, false, false, false, false, false, false, null, null);
            listCustomRowPage.add(crp);
            totalRows += totRowsHeader;
            
            //Mostro l'intestazione del conto amministrativo
            crp = new CustomRowPage(false, false, false, true, false, false, false, false, false, custListRigaPreFatt, null);
            listCustomRowPage.add(crp);
            totalRows += totHeaderContoAdmin;
                    
        } //if(addTableHeader)
        
        return totalRows;
    }
    
    // METODO FILTRO FATTURE
    public void filterFatt(){
    	
        String codiceDa = annoDa+meseDa;
        String codiceA  = annoA+meseA;

        //13/03/2012:ABorsani: aggiunto campo Z_Importo_Inter_Spese__c
        myfatture = [SELECT Id, Name, Z_CAT__c, Z_Spesa__c, Z_ModuliNum__c, Z_ImportoTotale__c, Z_Stato__c, Z_Importo_Inter_Spese__c, Z_Mod_Amministrativi__c 
                     FROM Z_FatturaMensileCAT__c 
                     WHERE Z_CAT__c =: catUser.AccountId AND Z_Periodo__r.Z_CodicePeriodo__c >=:codiceDa 
                            AND Z_Periodo__r.Z_CodicePeriodo__c <=:codiceA];
    }
    
    // PICKLIST SELEZIONE MESE
    public List<Selectoption> getMonth(){
    	
        List<Selectoption> options = new List<Selectoption>();
        options.add(new SelectOption('01','Gennaio'));
        options.add(new SelectOption('02','Febbraio'));
        options.add(new SelectOption('03','Marzo'));
        options.add(new SelectOption('04','Aprile'));
        options.add(new SelectOption('05','Maggio'));
        options.add(new SelectOption('06','Giugno'));
        options.add(new SelectOption('07','Luglio'));
        options.add(new SelectOption('08','Agosto'));
        options.add(new SelectOption('09','Settembre'));
        options.add(new SelectOption('10','Ottobre'));
        options.add(new SelectOption('11','Novembre'));
        options.add(new SelectOption('12','Dicembre'));
        return options;
    }
    
    // PICKLIST SELEZIONE ANNO
    public List<Selectoption> getYear(){
    	
        List<Selectoption> options = new List<Selectoption>();
        Integer year = Date.today().year();
        for (Integer i=-5; i <= 5; i++) {
            options.add(new SelectOption(String.valueOf(year + i),String.valueOf(year + i)));
        }
        return options;
    }
    
    // Classe che rappresenta il contenitore delle righe prefatturato mensile
    // raggruppate per conto amministrativo
    public class CustomListRigaPreFatt{
    	
        public String numConto                      {get;set;}
        public List<CustomRigaPreFatt> listRFCAT    {get;set;}
        public String sTotInterv                    {
                                                     get{return (listRFCAT==null)?'0':String.valueOf(listRFCAT.size());}
                                                     set;
                                                    }
                                
        public String sTotImporto                   {
                                                     get{return StringUtilities.formatDecimali(totImporto);}
                                                     set;
                                                    }
        double totImporto = 0;
        
        //23/12/2011:ABorsani: sostituito campo Z_TotaleInterventi__c con Z_Importo_Tot__c
        public CustomListRigaPreFatt(Z_RigheFatturaCAT__c rigaFattCAT){
        
            numConto = rigaFattCAT.Z_ModuloIntervento__r.Z_ContoAmministrativo__c;
            listRFCAT = new List<CustomRigaPreFatt>();
            listRFCAT.add(new CustomRigaPreFatt(rigaFattCAT));
            totImporto += (rigaFattCAT.Z_TotaleInterventi__c==null?0:rigaFattCAT.Z_Importo_Tot__c);
        }
        
        public void add(Z_RigheFatturaCAT__c rigaFattCAT){
            listRFCAT.add(new CustomRigaPreFatt(rigaFattCAT));
            totImporto += (rigaFattCAT.Z_TotaleInterventi__c==null?0:rigaFattCAT.Z_Importo_Tot__c);
        }
    }
    
    //Classe che rappresenta la singola riga prefatturato mensile
    public class CustomRigaPreFatt{
    	
        public Z_RigheFatturaCAT__c rigaFattCAT     {get;set;}
        public String sDataIntervento               {get;set;}
        
        //12/03/2012:ABorsani: aggiunto campo per gestire visualizzazione numero intervento
        public boolean isAdminModulo				{get; set;}
        
        //23/12/2011:ABorsani: sostituito campo Z_TotaleInterventi__c con Z_Importo_Tot__c
        public String sImporto                      {
                                                     get{return (rigaFattCAT.Z_Importo_Tot__c==null)?
                                                                        StringUtilities.formatDecimali(0):
                                                                        StringUtilities.formatDecimali(Double.valueOf(rigaFattCAT.Z_Importo_Tot__c));}
                                                     set;
                                                    } 
        
        //16/02/2017:ABorsani:aggiunto
        public String snumOrd	{get; set;}
         
        public CustomRigaPreFatt(Z_RigheFatturaCAT__c rigaFattCAT){
            sDataIntervento = rigaFattCAT.Z_ModuloIntervento__r.Z_DataIntervento__c==null?
                                    null: rigaFattCAT.Z_ModuloIntervento__r.Z_DataIntervento__c.format();
            this.rigaFattCAT = rigaFattCAT;
            
            isAdminModulo = rigaFattCAT.Z_ModuloIntervento__r.RecordType.DeveloperName== Cost.ModInt_RtName_Amm;
            
            //21/02/2017:ABorsani:aggiunto per individuazione conto amministrativo
            String key = String.isNotBlank(rigaFattCAT.Z_ModuloIntervento__r.Z_ContoAmministrativoId__r.Name)?
            				rigaFattCAT.Z_ModuloIntervento__r.Z_ContoAmministrativoId__r.Name.toLowerCase():
            					(String.isNotBlank(rigaFattCAT.Z_ModuloIntervento__r.Z_ContoAmministrativo__c)?
            						rigaFattCAT.Z_ModuloIntervento__r.Z_ContoAmministrativo__c.toLowerCase():null);
            snumOrd = mapContAmmOdl.containsKey(key)? mapContAmmOdl.get(key).Z_NumeroOrdine__c: null;
        }
    }
    
    //03/01/2012:ABorsani: classe che rappresenta la singola pagina da stampare
    public class CustomRowPage{
        
        public boolean breakPage                        {get; set;}     //Salta la pagina
        public boolean showGlobalHeader                 {get; set;}     //Mostra l'intestazionde della pagina
        public boolean showTableHeader                  {get; set;}     //Mostra l'intestazione della tabella delle righe prefattura
        public boolean showTableContoAdminHeader        {get; set;}     //Mostra l'intestazione del conto amministrativo
        public boolean showPrefatturaRow                {get; set;}     //Mostra la riga di prefattura
        public boolean showFooterSingleContoAdmin       {get; set;}     //Mostra il totale del conto amministrativo
        public boolean showFooterAllContiAdmin          {get; set;}     //Mostra il totale di tutti i conti amministrativi ricavati 
                                                                        //dalla prefattura mensile CAT
        public boolean showFooterTotalSingleContoAdmin  {get; set;}     //Mostra i totali per singolo conto amministrativo
        public boolean showPageFooter                   {get; set;}     //Mostra il totale degli importi ricavati dalla
                                                                        //prefattura mensile CAT
        public CustomListRigaPreFatt contoAdmin         {get; set;}
        public CustomRigaPreFatt rigaFatt               {get; set;}
        
        public CustomRowPage(boolean breakPage, boolean showGlobalHeader, boolean showTableHeader, boolean showTableContoAdminHeader,
                             boolean showPrefatturaRow, boolean showFooterSingleContoAdmin, boolean showFooterAllContiAdmin,
                             boolean showFooterTotalSingleContoAdmin, boolean showPageFooter,
                             CustomListRigaPreFatt contoAdmin, CustomRigaPreFatt rigaFattCat){
                                
            this.breakPage                          = breakPage;
            this.showGlobalHeader                   = showGlobalHeader;
            this.showTableHeader                    = showTableHeader;
            this.showTableContoAdminHeader          = showTableContoAdminHeader;
            this.showPrefatturaRow                  = showPrefatturaRow;
            this.showFooterSingleContoAdmin         = showFooterSingleContoAdmin;
            this.showFooterAllContiAdmin            = showFooterAllContiAdmin;
            this.showFooterTotalSingleContoAdmin    = showFooterTotalSingleContoAdmin;
            this.showPageFooter                     = showPageFooter;
            this.contoAdmin                         = contoAdmin;
            this.rigaFatt                           = rigaFattCat;
        }
        
    }

}