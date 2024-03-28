/**
*   Autore:         Andrea Borsani
*   Data creazione: 24/02/2014
*   Descrizione:    Getisce i prezzi sui preventivi CEB
*
**/
public with sharing class Offerta_ManagePrice_CEB {

    public CustOff                      offerta             {get; set;}
    public List<CustGrpOff>             gruppi              {get; set;}
    //public List<CustGrpComm>            listGrpComm         {get; set;}
    public UserPermission__c            userPermission      {get; set;}
    public transient Schema.FieldSet    fsGrp               {get; set;}
    
    public boolean manageMargine                            {get; set;}     
    public Z_VisibilitaCampiPrevSistema__c  fieldVisible    {get; set;}
    
    public Map<String,boolean> mapProdFamilyEditable        {get; set;}
    public Decimal             margineOff                   {get; set;}
    
    Set<String> setProdFamiliesEditable;
    
    public boolean              isActivePrezzo     {get; set;}
    public boolean              isActiveSconto     {get; set;}
    public boolean              isActiveMargine    {get; set;}
    
    String fieldPrezzo      = sObjectType.Z_Gruppo_offerta__c.Fields.Z_TotaleVendita__c.getName();
    String fieldSconto      = sObjectType.Z_Gruppo_offerta__c.Fields.Z_Sconto__c.getName();
    String fieldMargine     = sObjectType.Z_Gruppo_offerta__c.Fields.Z_Margine__c.getName();
    
    integer scaleSconto         = Z_RigaOfferta__c.Z_Sconto__c.getDescribe().getScale();
    integer scaleMargine        = Z_RigaOfferta__c.Z_Margine__c.getDescribe().getScale();
    integer scaleQuantity       = Z_RigaOfferta__c.Z_Quantity__c.getDescribe().getScale();
    integer scalePrVend         = Z_RigaOfferta__c.Z_PrezzoVendita__c.getDescribe().getScale();
    
    //public boolean              isActiveLevelProd       {get; set;}
    //public boolean              isActiveLevelGruppo     {get; set;}
    //public boolean              isActiveLevelOfferta    {get; set;}
    
    public Id                   selGrpId                {get; set;}
    public boolean              isValidOff              {get; set;}
    
    public Enum Propagazione   {Prezzo, Margine}
    String idOfferta;

    Map<Id,String> mapSelLevel  = new Map<Id,String>(); 

    public Offerta_ManagePrice_CEB(ApexPages.StandardController stdCtrl){
        
        try{
            
            isValidOff          = true;
            idOfferta           = stdCtrl.getId();
            userPermission      = UserPermission__c.getInstance();
            fieldVisible        = new Z_VisibilitaCampiPrevSistema__c();
            manageMargine       = false;
            
            //************ DETERMINAZIONE FAMIGLIE PRODOTTO MODIFICABILI - Inizio
            mapProdFamilyEditable = new Map<String,boolean>();
            setProdFamiliesEditable = new Set<String>();
            
            //Determino le famiglie modificabili tramite custom setting
            if(userPermission.ProductFamiliesEditable__c!=null)
                for(String family: userPermission.ProductFamiliesEditable__c.split(','))
                    setProdFamiliesEditable.add(family.trim());
                        
           //************ DETERMINAZIONE FAMIGLIE PRODOTTO MODIFICABILI - Fine            
            
            loadOffertaGrpRighe();
            
        }catch(Exception e){
            
            isValidOff = false;
            SystemMessage.messageError(SystemMessage.getWellFormedMessage(e));
        }
        
    }
    
    boolean checkStatoOfferta(){
        
        boolean retVal = true;
        try{
            
            List<Z_Offerta__c> listOff =[ select id,Z_Stato__c 
                                          from Z_Offerta__c
                                          where id=:idOfferta and (Z_Tipo__c=:Cost.RP_SISTEMA_CEB OR Z_Tipo__c=:Cost.RP_SISTEMA_RTA)];
            
            if(!listOff.isEmpty()){
                                          
                Z_Offerta__c tmpOff = listOff[0];
            
                if (tmpOff.Z_Stato__c == Cost.OFFERTA_STAGE_InLavorazione || tmpOff.Z_Stato__c == Cost.OFFERTA_STAGE_ELABORATA) {
                    isValidOff = true;
                } else {
                    isValidOff = false;
                    SystemMessage.messageWarning('E\' possibile operare quando lo stato corrisponde a ['+Cost.OFFERTA_STAGE_InLavorazione+'] o ['+Cost.OFFERTA_STAGE_ELABORATA+']. Stato attuale:['+offerta.off.Z_Stato__c+']');
                    retVal = false;
                }
                
            }else{
                
                isValidOff = false;
                SystemMessage.messageWarning(sObjectType.Z_Offerta__c.getLabel()+' NON valido: deve essere di tipo CEB/RTA');
                retVal = false;
            }
            
        }catch(Exception e){
            
            isValidOff = false;
            ApexPages.addMessages(e);
            retVal = false;
        }
            
        return retVal;
    }
    
    public void EnableColumn(){
        
        //Identifico il gruppo da aggiornare
        CustGrpOff tmpCustGrpOff = detectCurrentGroup();
        
        system.debug('$$$ tmpCustGrpOff '+tmpCustGrpOff);
        if(tmpCustGrpOff!=null){
            
            tmpCustGrpOff.enableColumn();
            /*
            isActivePrezzo = (tmpCustGrpOff.selProp==Propagazione.Prezzo.Name());
            //isActiveSconto = (selectedVal==fieldSconto);
            isActiveMargine= (tmpCustGrpOff.selProp==Propagazione.Margine.Name());
            
            system.debug('$$$ isActivePrezzo '+isActivePrezzo+
                        ' - isActiveSconto '+isActiveSconto+' - isActiveMargine '+isActiveMargine);
            */
        }     
    } 
    
    void loadOffertaGrpRighe(){
        
        //24/10/2013:ABorsani: aggiunto campo Z_MargMedGGFTC__c
        List<Z_Offerta__c> voff = [select id, Name, Z_Tipo__c, Z_Margine__c,Z_Sconto__c, 
                                            Z_TotaleVendita__c, Z_TotaleListino__c,
                                            Z_MargineMedioGG__c, Z_Costo__c,
                                            /*Dario Buitta 2023-09-11 Pulizia ,Z_TotCommissioning__c,
                                            Z_TotaleAcconto__c, Z_TotaleSaldo__c,*/
                                            Z_Stato__c, Z_Num_QMC__c, Z_CostoMontaggio__c,Z_TotalePRI__c,
                                            Z_TotaleCostoNONBT_riv__c,Z_TotaleGG__c, Z_TotalePrezzoGG__c,
                                            Z_Testaletto__c, Z_TipoBarra__c,Z_LungBarraTestaletto__c,
                                            Z_ColoreTestaletto__c, Z_Note__c,Z_CostoImballo__c,
                                            Z_CostoTrasporto__c, Z_Trasporto__c,Z_TipoImballo__c,
                                            Z_Listino__c, Z_Listino__r.Name,Z_Totale__c,
                                            Z_Listino__r.Z_Validita_Listino__c,
                                            Z_Sistemi__c, Z_AltitudineInstallazione__c,
                                            Z_ClasseIsolamentoPrimario__c,
                                            Z_ClasseIsolamentoSecond__c,Z_Frequenza__c,Z_GruppoVettoriale__c,
                                            Z_Installazione__c,Z_MaterialeAvvolgimenti__c, Z_PerditeCarico__c,
                                            Z_PerditeVuoto__c,Z_PotenzaServizioContinuo__c,Z_Quantita__c,
                                            Z_Raffreddamento__c,Z_RegolazioniTensione__c,Z_TemperaturaAmbiente__c,
                                            Z_Tensione_CortoCircuito__c,Z_TensionePrimaria__c,Z_TensioneSecondaria__c,
                                            Z_Commissioning__c,Z_Sopralluogo__c,
                                            Z_PreventivoVeloce__c,Z_NoteSopralluogo__c,Z_Applicazione__c,
                                            Z_CadutaTensione__c, Z_FasePolo__c,Z_GradoProtezioneIP__c,
                                            Z_MaterialeConduttori__c,Z_Neutro__c,
                                            Z_NeutroPercentuale__c,Z_Portata__c,Z_Percentuale__c,
                                            //Z_Richiesta_Preventivo__r.Z_VenditaDiretta__c,    /*Dario Buitta 2023-09-08 Pulizia
                                            Z_MargMedGGFTC__c
                                   from Z_Offerta__c
                                   where id= :idOfferta];
        
        String fieldSetName;
        
        Offerta__c offCS = Offerta__c.getInstance();
        
        if(!vOff.isEmpty()){
                        
            //Offerta__c offCS = Offerta__c.getInstance(); 
            
            fieldSetName = offCS.PrefixFieldsetManagePrice__c+vOff[0].Z_Tipo__c;
            
            //Verifico la presenza di fieldSet sull'offerta
            Schema.FieldSet fsOff;
            List<Schema.FieldSet> listFs = Z_Offerta__c.SObjectType.getDescribe().FieldSets.getMap().values();
            for(Schema.FieldSet fs: listFs)
                if(fs.getLabel()== fieldSetName){
                    
                    fsOff = fs;
                    break;
                }
            
            offerta = new CustOff(vOff[0],fsOff);
            
            checkStatoOfferta();
            
            List<Z_VisibilitaCampiPrevSistema__c> listVisibilita = 
                [Select Z_Sistema__c, Z_Sconto__c, Z_Quantita__c, Z_PrezzoVendita__c, Z_PrezzoUnitarioVariabile__c, 
                    Z_PrezzoListino__c, Z_PrezzoListinoFisso__c, Z_Posizione__c, Z_NoteDim__c, Z_Margine__c, 
                    Z_MargineModifica__c, Z_LivelloGrpPrevSist__c, Z_DimU__c, Z_DimC__c, Z_DimB__c, Z_DimA__c, 
                    Z_Descrizione__c, Z_DescrTradotta__c, Z_CostoFisso__c, Z_CostoUdM__c, Z_CostoUnitarioTotale__c,
                    Z_TotaleCosto__c, Z_CodProd__c, Z_PrezzoGGFisso__c , Z_PrezzoGGVar__c, Z_PrezzoGGFinale__c,
                    Z_NumFinestre__c, Z_NoteFinestre__c,Z_Maggiorazione__c 
                From Z_VisibilitaCampiPrevSistema__c
                where Z_Sistema__c INCLUDES(:offerta.off.Z_Tipo__c)];
            
            system.debug('$$$ listVisibilita '+listVisibilita);
            
            if(!listVisibilita.isEmpty())
                fieldVisible = listVisibilita[0];
                
            margineOff =  offerta.off.Z_Margine__c; 
        }       
        
        //Identifico il fieldSet sui gruppi dell'offerta in base al tipo dell'offerta
        List<Schema.FieldSet> listFsGrp = Z_Gruppo_offerta__c.sObjectType.getDescribe().FieldSets.getMap().values();
        //Schema.FieldSet fsGrp;
        fieldSetName = offerta.off.Z_Tipo__c;
        for(Schema.FieldSet fs: listFsGrp)  
            if(fs.getLabel()==fieldsetName){
            
                fsGrp = fs;
                break;  
            }
        
        system.debug('$$$ fsGrp '+fsGrp);
        gruppi = new List<CustGrpOff>();
        //integer grpIndex = 0;
        
        //15/09/2014:ABorsani:aggiunto campi Z_ArtAccess__c , Z_CodArtAccess__c, Z_QtaArtAcc__c e Z_Maggiorazione__c
        //12/03/2018:ABorsani:aggiunto campo Z_DataRifCostoPri__c per CRM-941:Inserire la data di variazione del costo sulla riga preventivo di sistema
        List<Z_Gruppo_offerta__c> tmplistGrpOff = [select Id,Name,Z_QuadroMontatoCablato__c,currencyIsoCode, Z_Quantita__c,Z_Tempo_Montaggio__c,Z_TotaleListinoNOQMC__c, Z_TotaleListinoGG__c,
                                                        Z_MargineMedioGG__c, Z_TotaleCosto__c, Z_TotaleVendita__c,Z_Sconto__c,
                                                        Z_Margine__c,Z_TotaleListino__c, Z_CostoMontaggioQMC__c,Z_TotaleCostoPRI__c,
                                                        Z_Totale_costo_NON_BT_rivalutato__c, Z_TotaleGG__c,Z_Indicizzazione__c,Z_Note_Validita__c,
                                                        Z_Offerta__r.Z_MargMedGGFTC__c, Z_TotQMC_ListinoStandard__c, Z_TotQMC_ListinoGG__c,Z_Descrizione_Articolo_Speciale__c,
                                                        Z_GestioneLotti__c,Z_ArtAccess__c , Z_CodArtAccess__c, Z_QtaArtAcc__c,
                                                        (Select id, Z_PrezzoListinoFisso__c,/*Z_ListinoGG_Fisso__c,Z_ListinoGG_Var__c,*/Z_PrezzoGG__c,
                                                                /*Z_PrezzoUnitarioVariabile__c,*/ Z_PrezzoListino__c,/*Z_Sconto__c, */Z_PrezzoVendita__c,/*, Z_TotaleVendita__c,*/
                                                                Z_Costo__c,/*Z_CostoUdM__c,Z_CostoUnitarioTotale__c,Z_CostoMontaggio__c,*/Z_Margine__c,/* Z_QMC_ScontoBT1__c,Z_QMC_ScontoBT2__c,
                                                                Z_QMC_ScontoBT3__c, Z_QMC_AumentoBT1__c, Z_QMC_AumentoBT2__c,Z_QMC_ScontoLG1__c,Z_QMC_ScontoLG2__c,
                                                                Z_QMC_ScontoLG3__c,Z_QMC_AumentoLG1__c,Z_QMC_AumentoLG2__c, Z_QMC_AumentoMontaggio1__c, 
                                                                Z_QMC_AumentoMontaggio2__c, Z_CostoMontaggioSTC__c, Z_QMC_AumentoNONBT1__c, Z_QMC_AumentoNONBT2__c,
                                                                Z_ListinoGG__c, */Z_QMC__c, Z_NON_BT_LG__c, Z_MargineMedioGG__c, Z_Quantity__c, /*Z_DescrTradotta__c, Z_DimA__c,
                                                                Z_DimB__c, Z_DimC__c, Z_DimU__c, Z_NumFinestre__c,Z_ScontoMedioGG__c,Z_ScontoBase__c,
                                                                Z_CostoManodoperaSTC__c, Z_Posizione__c,*/Z_Prodotto__c,Z_CodiceProdotto__c,/*Z_Marchio__c,*/
                                                                Z_Prodotto__r.Family, Z_Prodotto__r.Name, /*Z_Prodotto__r.Z_Dimensione__c, Z_Descrizione__c,
                                                                Z_NoteFinestre__c,*/Z_NoPrezzoListino__c,/*Z_NoPrezzoListinoGG__c, Z_AumentoCostoNONBT__c,*/
                                                                Z_QuantityLotto2__c, Z_QuantityLotto3__c,Z_ListinoGG__c,
                                                                Z_PrezzoLotto1__c, Z_PrezzoLotto2__c, Z_PrezzoLotto3__c, Z_CostoLotto1__c, Z_CostoLotto2__c, Z_CostoLotto3__c,
                                                                Z_PrezzoGGLotto1__c,Z_PrezzoGGLotto2__c,Z_PrezzoGGLotto3__c, Z_MargineLotto1__c, Z_MargineLotto2__c, Z_MargineLotto3__c,
                                                                Z_Maggiorazione__c, Z_DataRifCostoPri__c, Z_DataRifCostoPriLotto1__c, Z_DataRifCostoPriLotto2__c,
                                                                Z_DataRifCostoPriLotto3__c
                                                        from Righe_Offerta__r
                                                        order by Z_Posizione__c, Name NULLS LAST) 
                                                   from Z_Gruppo_offerta__c
                                                   where Z_Offerta__c=:offerta.off.Id
                                                   order by Name];
        
        CustGrpOff tmpGrpCust;
        
        boolean showMargineOption = sObjectType.Z_RigaOfferta__c.Fields.Z_Margine__c.Accessible && fieldVisible.Z_Margine__c;
        for(Z_Gruppo_offerta__c grpOff: tmplistGrpOff){
            
            tmpGrpCust = new CustGrpOff(grpOff, setProdFamiliesEditable, fsGrp, offCS, showMargineOption);
            
            //Imposto l'eventuale modalità di lavoro a margine: il default è per prezzo
            if(mapSelLevel.containsKey(grpOff.Id)){
                tmpGrpCust.selProp = mapSelLevel.get(grpOff.Id);
                tmpGrpCust.enableColumn();
            }
            
            gruppi.add(tmpGrpCust);
            
            /*
            if(gruppi[grpIndex].missingCost && !offerta.missingCost){
                offerta.missingCost = true;
                //offerta.regeneratePickListProp();
            }
            grpIndex++;
            */
        }
        
        mapSelLevel.clear();
    }
    
    public PageReference esci(){
        
        return (offerta!=null? new PageReference('/'+offerta.off.Id): 
                                new ApexPages.Standardcontroller(new Z_Offerta__c()).cancel());
    }
    
    public void applicaMargGG(){
        
        if(checkStatoOfferta()){
            
            //Identifico il gruppo da aggiornare
            CustGrpOff tmpCustGrpOff = detectCurrentGroup();
            
            if(tmpCustGrpOff!=null){
                   
                selGrpId = tmpCustGrpOff.grpOff.Id;
                
                //Applico il valore sulle righe del gruppo
                List<Z_RigaOfferta__c> listRigaOff = new List<Z_RigaOfferta__c>();
                
                for(Z_RigaOfferta__c rigaOff: [select id, Z_MargineMedioGG__c
                                                from Z_RigaOfferta__c
                                                where Z_GruppOfferta__c = :selGrpId]){
    
                    rigaOff.Z_MargineMedioGG__c = tmpCustGrpOff.fakeObjMargGG.Z_Num3Int2Dec__c; 
                    listRigaOff.add(rigaOff);                                   
                } //for(Z_RigaOfferta__c rigaOff:
    
                if(!listRigaOff.isEmpty()){
                    update listRigaOff;    
                 
                    salva();   
                }     
                
                system.debug('$$$ listRigaOff '+listRigaOff);
                
            } //if(tmpCustGrpOff!=null)
            
            //Ricarico il risultato a video
            //loadOffertaGrpRighe();
            
        }
    }
    
    //Salva le righe dell'offerta e gli eventuali prodotti di commissioning
    public PageReference salva(){
        
        PageReference pagina;
        Savepoint sp;
        
        try{
            
            if(checkStatoOfferta()){

                //Recupero i campi presenti nell'eventuale fieldSet per comporre la query dinamica
                String queryOff = 'Select Id';
                
                List<String> listFsmNameOff = new List<String>();
                if(offerta.listFields!=null && !offerta.listFields.isEmpty()){
                    
                    //Recupero l'elenco dei campi dell'oggetto
                    Map<String, Schema.sObjectField> mapOffFields = Z_Offerta__c.sObjectType.getDescribe().Fields.getMap();
                    String fieldName;
                    for(Schema.FieldSetMember fsm: offerta.listFields){
                        
                        //Verifico se l'utente possa aggiornare il campo
                        fieldName = fsm.getFieldPath();
                        if(mapOffFields.get(fieldName).getDescribe().isUpdateable()){   
                            
                            queryOff += ','+fieldName;
                            listFsmNameOff.add(fieldName);
                            
                        } //if(mapOffFields.get(fieldName).isUpdateable())
                    } //for(Schema.FieldSetMember fsm: offerta.listFields)
                } //if(offerta.listFields!=null && !offerta.listFields.isEmpty())
                
                queryOff += ' From Z_Offerta__c where id=:idOfferta for update';
                
                //Blocco l'offerta
                List<Z_Offerta__c> tmpOff = Database.query(queryOff);
                
                //Valorizzo i campi con i valori presenti sull'eventuale fieldSet
                sObject sObjOff = (sObject) tmpOff[0];
                for(String field: listFsmNameOff)   
                    sObjOff.put(field,offerta.off.get(field));

                List<Z_Gruppo_offerta__c> listGrp   = new List<Z_Gruppo_offerta__c>();

                List<Z_RigaOfferta__c> righeToUpdate =  new List<Z_RigaOfferta__c>();
                Z_RigaOfferta__c rigaToUpd,rigaOff;
                Z_Gruppo_offerta__c tmpGrpOff;
                
                List<String> listFsmNameGrp = new List<String>();
                if(!gruppi.isEmpty() && gruppi[0].fsGrpFields!=null && !gruppi[0].fsGrpFields.isEmpty()){
                    
                    //Recupero l'elenco dei campi dell'oggetto
                    Map<String, Schema.sObjectField> mapGrpFields = Z_Gruppo_offerta__c.sObjectType.getDescribe().Fields.getMap();
                    String fieldName;
                    
                    for(Schema.FieldSetMember fsm: gruppi[0].fsGrpFields){
                        
                        //Verifico se l'utente possa aggiornare il campo
                        fieldName = fsm.getFieldPath();
                        if(mapGrpFields.get(fieldName).getDescribe().isUpdateable())
                            listFsmNameGrp.add(fieldName);
                            
                    } //for(Schema.FieldSetMember fsm: gruppi[0].fsGrpFields)
                } //if(!gruppi.isEmpty() && gruppi[0].fsGrpFields!=null && !gruppi[0].fsGrpFields.isEmpty())
                
                //06/02/2013:ABorsani: in base al flag "Vendita Diretta" della Richiesta Preventivo
                //boolean isVenditaDiretta = offerta.off.Z_Richiesta_Preventivo__r.Z_VenditaDiretta__c;     /*Dario Buitta 2023-09-08 Pulizia
                
                Z_Gruppo_offerta__c grpOff;
                sObject sObjGrp;
                
                String selOptPrice = Propagazione.Prezzo.Name();
                String selOptMarg = Propagazione.Margine.Name();
                
                Map<Id,Z_RigaOfferta__c> mapRigheOffDb = new Map<Id,Z_RigaOfferta__c>(
                                                    [select id, Z_PrezzoListino__c, Z_Costo__c, Z_MargineMedioGG__c, Z_CostoUnitarioTotale__c,
                                                            Z_AumentoCostoNONBT__c, Z_CostoMontaggioSTC__c, Z_GruppOfferta__r.Z_QuadroMontatoCablato__c,
                                                            Z_NON_BT_LG__c, Z_CostoUdM__c, Z_TotDimensioni__c
                                                     from Z_RigaOfferta__c 
                                                     where Z_Offerta__c=:idOfferta
                                                     for update]
                                               );
                
                //22/12/2015:ABorsani:aggiunta istruzione
                String qtaArtAccessName = Z_Gruppo_offerta__c.Z_QtaArtAcc__c.getDescribe().getName();
                
                for(CustGrpOff custGruppo: gruppi){
                    
                    if(custGruppo.fsGrpFields!=null && !custGruppo.fsGrpFields.isEmpty()){
                        tmpGrpOff = custGruppo.grpOff;
                        
                        grpOff = new Z_Gruppo_offerta__c(Id= tmpGrpOff.Id);
                        
                        //Valorizzo i campi con i valori presenti sull'eventuale fieldSet
                        sObjGrp = (sObject) grpOff;
                        for(String field: listFsmNameGrp){
                        	
                            sObjGrp.put(field,tmpGrpOff.get(field));
                            
                            //22/12/2015:ABorsani:la qta art access corrisponde alla quantità del gruppo
                            system.debug('ribalta QTA' + tmpGrpOff.get(field));

                            if(!tmpGrpOff.Z_GestioneLotti__c && field==qtaArtAccessName && tmpGrpOff.get(field)!=null && tmpGrpOff.get(field)!=0){

                                 sObjGrp.put(Z_Gruppo_offerta__c.Z_Quantita__c.getDescribe().getName(),tmpGrpOff.get(field));
                            }

                        }
                        
                        system.debug('$$$ grpOff '+grpOff);
                        
                        listGrp.add(grpOff);
                    } //if(custGruppo.fsGrpFields!=null && !custGruppo.fsGrpFields.isEmpty())
                    
                    system.debug('$$$ gruppo '+custGruppo.grpOff.Name);
                 
                    Map<Id,Z_RigaOfferta__c> mapRigaOff = new Map<Id,Z_RigaOfferta__c>();
                    decimal costoUpd, priceUpd, qtyUpd, margMedGG;
                    Z_RigaOfferta__c tmpRigaOffDb;
                    
                    for(CustRigaoff custRiga: custGruppo.listRigaOff){
                            
                        rigaOff = custRiga.rigaOff;
                        
                        if(!mapRigaOff.containsKey(rigaOff.Id)){
                            
                            rigaToUpd = new Z_RigaOfferta__c(Id= rigaOff.Id);
                            mapRigaOff.put(rigaOff.Id, rigaToUpd);
                            
                            righeToUpdate.add(rigaToUpd);
                        }else
                            rigaToUpd =  mapRigaOff.get(rigaOff.Id);
                        
                        //Calcolo del prezzo quando cambia il margine
                        
                     
                        qtyUpd   = (rigaOff.Z_Quantity__c==null?0:rigaOff.Z_Quantity__c);
                        costoUpd = (rigaOff.Z_Costo__c==null?0:rigaOff.Z_Costo__c);
                     
                        system.debug('$$$ qtyUpd '+qtyUpd+ ' - costoUpd '+costoUpd);
                           
                        if(custGruppo.selProp==selOptMarg){
                        
                            if(!mapSelLevel.containsKey(grpOff.Id))
                                mapSelLevel.put(grpOff.Id,selOptMarg);
                                
                            //Calcolo il prezzo e sconto dal margine
                            tmpRigaOffDb = mapRigheOffDb.containsKey(rigaOff.Id)? mapRigheOffDb.get(rigaOff.Id): null;
                            
                            Decimal margine =  custRiga.fakeObjMargine.Z_Num3Int2Dec__c!=null? custRiga.fakeObjMargine.Z_Num3Int2Dec__c : 0;
                            if(margine.scale()>scaleMargine)
                                margine = margine.setScale(scaleMargine,RoundingMode.HALF_UP);
                            margine = margine/100;
                            
                            Decimal aumentoCostoNonBT = (tmpRigaOffDb.Z_NON_BT_LG__c=='Si'? (tmpRigaOffDb.Z_AumentoCostoNONBT__c!=null? tmpRigaOffDb.Z_AumentoCostoNONBT__c: 0):0);
                            aumentoCostoNonBT = costoUpd * (1+aumentoCostoNonBT/100);
                            Decimal costoVar = (tmpRigaOffDb.Z_CostoUdM__c!=null? tmpRigaOffDb.Z_CostoUdM__c:0);
                            
                            Decimal costo = aumentoCostoNonBT+ (costoVar * tmpRigaOffDb.Z_TotDimensioni__c)+
                                            (tmpRigaOffDb.Z_GruppOfferta__r.Z_QuadroMontatoCablato__c? tmpRigaOffDb.Z_CostoMontaggioSTC__c:0);
                            system.debug('$$$ costoUpd '+costoUpd+' - tmpRigaOffDb.Z_AumentoCostoNONBT__c '+tmpRigaOffDb.Z_AumentoCostoNONBT__c);
                            //tmpRigaOffDb!=null?tmpRigaOffDb.Z_CostoUnitarioTotale__c: costoUpd;

                            /*Dario Buitta 2023-09-08 Pulizia
                            if(isVenditaDiretta)
                                priceUpd = costo /(1-margine);
                            else{*/
                                
                                //margMedGG = tmpRigaOffDb!=null? tmpRigaOffDb.Z_MargineMedioGG__c : custGruppo.fakeObjMargGG.Z_Num3Int2Dec__c;
                                margMedGG = tmpRigaOffDb.Z_MargineMedioGG__c!=null? tmpRigaOffDb.Z_MargineMedioGG__c:0;
                                Decimal denominatore = (1-( margMedGG/100));
                                Decimal margT = (1-margine);
                                priceUpd = (costo /margT)/ denominatore;
                            
                                //system.debug('$$$ costo '+costo+' - margT '+margT+' - denominatore '+denominatore+ ' - priceUpd '+priceUpd+' - margMedGG '+margMedGG);
                                
                            //} /*Dario Buitta 2023-09-08 Pulizia
                            
                            if(priceUpd.scale()>scalePrVend)
                                priceUpd = priceUpd.setScale(scalePrVend,RoundingMode.HALF_UP);
                            
                            system.debug('$$$ rigaOff.Z_PrezzoListino__c '+rigaOff.Z_PrezzoListino__c + ' - priceUpd '+priceUpd+
                                            ' - rigaOff.Z_Costo__c '+rigaOff.Z_Costo__c+' - margine '+margine+
                                            ' - margMedGG '+margMedGG+ ' - rigaToUpd.Z_PrezzoVendita__c '+rigaToUpd.Z_PrezzoVendita__c+
                                            ' - qtyUpd '+qtyUpd);
                        }else
                            //priceUpd = (rigaOff.Z_PrezzoListinoFisso__c==null?0:rigaOff.Z_PrezzoListinoFisso__c);
                            priceUpd = (rigaOff.Z_PrezzoVendita__c==null?0:rigaOff.Z_PrezzoVendita__c);
                        
                        system.debug('$$$ rigaOff.Z_PrezzoListino__c '+rigaOff.Z_PrezzoListino__c+' - rigaOff.Z_PrezzoListinoFisso__c '+rigaOff.Z_PrezzoListinoFisso__c+
                                    ' - custRiga.numLotto '+custRiga.numLotto);
                                    
                        //Calcolo dello sconto
                        Decimal disc;
                        
                        if(custRiga.numLotto==1 || custRiga.numLotto==0){
                            
                            Decimal prezzoListino = (custRiga.numLotto==1)?0:
                                                    (custRiga.prodFamEdit || custRiga.rigaOff.Z_NoPrezzoListino__c)?rigaOff.Z_PrezzoListinoFisso__c:rigaOff.Z_PrezzoListino__c;
                            
                            if(prezzoListino==0 || prezzoListino==null)
                                disc = 0;
                            else{
                                disc = (prezzoListino - priceUpd)/prezzoListino;
                                
                                //12/11/2013:ABorsani: creato metodo per arrotondamento
                                disc = Offerta_Utils.arrotondaSconto(disc, scaleSconto);
                            }
                            
                            rigaToUpd.Z_Sconto__c = disc *100;
                            system.debug('$$$ rigaToUpd.Z_Sconto__c '+rigaToUpd.Z_Sconto__c+ '- priceUpd '+priceUpd);
                        }
                        
                        if(custRiga.numLotto==1){
                            
                            rigaToUpd.Z_Quantity__c             = qtyUpd;
                            rigaToUpd.Z_PrezzoVendita__c        = priceUpd;
                            rigaToUpd.Z_PrezzoListinoFisso__c   = priceUpd;
                            rigaToUpd.Z_PrezzoLotto1__c         = priceUpd;
                            rigaToUpd.Z_Costo__c                = costoUpd;
                            rigaToUpd.Z_CostoLotto1__c          = costoUpd;
                            
                            system.debug('$$$ rigaToUpd.Z_Quantity__c '+rigaToUpd.Z_Quantity__c+
                                            ' - rigaToUpd.Z_PrezzoLotto1__c '+rigaToUpd.Z_PrezzoLotto1__c+
                                            ' - rigaToUpd.Z_CostoLotto1__c '+rigaToUpd.Z_CostoLotto1__c);
                            
                        }else
                            if(custRiga.numLotto==2){
                            
                                system.debug('$$$ rigaToUpd.Z_QuantityLotto2__c '+rigaToUpd.Z_QuantityLotto2__c+
                                            ' - rigaToUpd.Z_PrezzoLotto2__c '+rigaToUpd.Z_PrezzoLotto2__c+
                                            ' - rigaToUpd.Z_CostoLotto2__c '+rigaToUpd.Z_CostoLotto2__c);
                            
                                rigaToUpd.Z_QuantityLotto2__c   = qtyUpd;
                                rigaToUpd.Z_PrezzoLotto2__c     = priceUpd;
                                rigaToUpd.Z_CostoLotto2__c      = costoUpd;                 
                            }
                        else
                            if(custRiga.numLotto==3){
                            
                                system.debug('$$$ rigaToUpd.Z_QuantityLotto3__c '+rigaToUpd.Z_QuantityLotto3__c+
                                            ' - rigaToUpd.Z_PrezzoLotto3__c '+rigaToUpd.Z_PrezzoLotto3__c+
                                            ' - rigaToUpd.Z_CostoLotto3__c '+rigaToUpd.Z_CostoLotto3__c);
                                            
                                rigaToUpd.Z_QuantityLotto3__c   = qtyUpd;
                                rigaToUpd.Z_PrezzoLotto3__c     = priceUpd;
                                rigaToUpd.Z_CostoLotto3__c      = costoUpd;                 
                            }
                        else{
                                //Prodotto Finito
                            
                            rigaToUpd.Z_Quantity__c             = qtyUpd;
                            
                            if(custRiga.prodFamEdit) //Per gli articoli speciali si aggiorna il costo
                                rigaToUpd.Z_Costo__c                = costoUpd;
                            
                            if(custRiga.prodFamEdit || custRiga.rigaOff.Z_NoPrezzoListino__c)
                                rigaToUpd.Z_PrezzoListinoFisso__c   = rigaOff.Z_PrezzoListinoFisso__c;
                            
                            rigaToUpd.Z_PrezzoVendita__c        = priceUpd;
                            rigaToUpd.Z_PrezzoLotto1__c         = null;
                            rigaToUpd.Z_CostoLotto1__c          = null;
                            rigaToUpd.Z_PrezzoLotto2__c         = null;
                            rigaToUpd.Z_CostoLotto2__c          = null;
                            rigaToUpd.Z_PrezzoLotto3__c         = null;
                            rigaToUpd.Z_CostoLotto3__c          = null;
                            
                            rigaToUpd.Z_QuantityLotto2__c       = null;
                            rigaToUpd.Z_QuantityLotto3__c       = null;
                        }
                        
                        if(!grpOff.Z_GestioneLotti__c)
                            rigaToUpd.Z_Maggiorazione__c = rigaOff.Z_Maggiorazione__c;
                        
                    system.debug('$$$ rigaToUpd '+rigaToUpd);
                    
                    }
                    
                    
                } //for(CustGrpOff custGruppo: gruppi)

                sp = Database.setSavepoint();
                
                //Aggiorno l'offerta
                if(!tmpOff.isEmpty())
                    update tmpOff;
                
                //Aggiorno i gruppi
                if(!listGrp.isEmpty())
                    update listGrp;
                
                if(!righeToUpdate.isEmpty()){
                	
                	for(Z_RigaOfferta__c trigaOff: righeToUpdate)
                		system.debug('$$$ trigaOff.Id '+trigaOff.Id+' - trigaOff.Z_DataRifCostoPRI__c '+trigaOff.Z_DataRifCostoPRI__c);
                	
                    upsert righeToUpdate;
                    
                }
                
                loadOffertaGrpRighe();
                        
            } //if(checkStatoOfferta())
            
        }catch(Exception e){
            
            if(sp!=null)
                Database.rollback(sp);
                
            //SystemMessage.messageError(e);
        }
        
        return pagina;
    }
    
    //Restituisce il gruppo su cui si deve applicare un calcolo
    CustGrpOff detectCurrentGroup(){
        
        system.debug('$$$ selGrpId '+selGrpId);
        CustGrpOff tmpCustGrpOff;
        for(CustGrpOff cGrpOff: gruppi){
            
            //system.debug('$$$ cGrpOff.grpOff '+cGrpOff.grpOff+
            //          '\nselGrpId '+selGrpId+'\n'+(cGrpOff.grpOff.Id == selGrpId));
            
            if(String.valueOf(cGrpOff.grpOff.Id) == String.valueOf(selGrpId)){
                
                tmpCustGrpOff = cGrpOff;
                break;
            }
        
        }
        return tmpCustGrpOff;
    }
    
    public class CustOff{
        
        public Z_Offerta__c off                         {get; set;}
        public List<Schema.FieldSetMember> listFields   {get; set;}
        public boolean      missingCost                 {get; set;}
         
        public CustOff(Z_Offerta__c off, Schema.FieldSet fs){
        
            missingCost = false;
            
            this.off    = off;
            
            if(fs!=null)
                listFields = fs.getFields();
        }

    }
    
    public class CustGrpOff{
        
        public Z_Gruppo_offerta__c  grpOff          {get; set;}
        public Z_FakeObject__c  fakeObjMargGG       {get; set;}
        public List<CustRigaOff>    listRigaOff {get; set;}
        
        public List<Schema.FieldSetMember>  fsGrpFields {get; set;}
        
        /*        
        public boolean      missingCost     {get; set;}
        */
        
        public String selProp                   {get; set;}
        public List<SelectOption>   listProp    {get; set;}
        
        
        public boolean isActivePrezzo   {get; set;} 
        public boolean isActiveMargine  {get; set;}
        
        
        
        public CustGrpOff(Z_Gruppo_offerta__c grpOff, Set<String> setProdFamiliesEditable,
                            Schema.FieldSet fsGrp, Offerta__c offCS, boolean showMargineOption){
            
            //missingCost = false;
            
            this.grpOff     = grpOff;
            
            listRigaOff = new List<CustRigaOff>();
            //integer rowIndex = 0;
            
            boolean isLotto;
            boolean isSpeciale;
            for(Z_RigaOfferta__c rigaOff: grpOff.Righe_Offerta__r){
                
                system.debug('$$$ setProdFamiliesEditable '+setProdFamiliesEditable+' - rigaOff.Z_Prodotto__r.Family '+rigaOff.Z_Prodotto__r.Family);
                isSpeciale = setProdFamiliesEditable.contains(rigaOff.Z_Prodotto__r.Family);
                isLotto =  isSpeciale && grpOff.Z_GestioneLotti__c;

                system.debug('$$$ isSpeciale '+isSpeciale);
                
                
                if(isLotto){
                    listRigaOff.add(new CustRigaOff(rigaOff.clone(true,true),isSpeciale,
                                            //grpOff.Z_QuadroMontatoCablato__c,
                                            offCS,1));
                    
                    listRigaOff.add(new CustRigaOff(rigaOff.clone(true,true),
                                            isSpeciale,
                                            //grpOff.Z_QuadroMontatoCablato__c,
                                            offCS,2));
                                            
                    listRigaOff.add(new CustRigaOff(rigaOff.clone(true,true),isSpeciale,
                                            //grpOff.Z_QuadroMontatoCablato__c,
                                            offCS,3));
                }else
                    listRigaOff.add(new CustRigaOff(rigaOff.clone(true,true),isSpeciale,
                                            //grpOff.Z_QuadroMontatoCablato__c,
                                            offCS,0));                        
                //if(listRigaOff[rowIndex].missingCost)
                //    missingCost = true;
                    
                //rowIndex++;
            }
            
            //24/10/2013:ABorsani: valore popolato di da campo su offerta
            fakeObjMargGG   = new Z_FakeObject__c(Z_Num3Int2Dec__c  =grpOff.Z_Offerta__r.Z_MargMedGGFTC__c);

            if(fsGrp!=null)
                fsGrpFields = fsGrp.getFields();
            
            listProp = new List<SelectOption>();
            listProp.add(new SelectOption(Propagazione.Prezzo.Name(), Propagazione.Prezzo.Name()));
            system.debug('$$$ showMargineOption '+showMargineOption);
            if(showMargineOption)
                listProp.add(new SelectOption(Propagazione.Margine.Name(), Propagazione.Margine.Name()));
               
            selProp = Propagazione.Prezzo.Name();
            
            enableColumn();
        }
        
        public void enableColumn(){
            
            isActivePrezzo = (selProp==Propagazione.Prezzo.Name());
            isActiveMargine= (selProp==Propagazione.Margine.Name());
        }
    }
    
    public class CustRigaOff{
        
        public Z_RigaOfferta__c rigaOff                 {get; set;}

        //Indica se la famiglia del prodotto risulta fra quelle modificabili
        public boolean prodFamEdit  {get; set;}
        public String testoLotto    {get; set;}
        public integer numLotto     {get; set;}
        
        public boolean missingTotPriceGG    {get; set;}
        
        public Z_FakeObject__c  fakeObjMargine  {get; set;}
        public Z_FakeObject__c  fakeObjPrezzoGG {get; set;}
        
        public CustRigaOff(Z_RigaOfferta__c rigaOff, boolean prodFamEdit, /*boolean isGruppoQMC,*/
                            Offerta__c offCS, integer numLotto){
            
            system.debug('$$$ rigaOff.Z_prezzoListino__c '+rigaOff.Z_prezzoListino__c+' - rigaOff.Z_PrezzoVendita__c '+rigaOff.Z_PrezzoVendita__c);
            
            this.rigaOff                = rigaOff;
            this.numLotto               = numLotto;
            this.testoLotto             = (numLotto==1?offCs.Z_ValoreLotto1__c: 
                                          (numLotto==2?offCs.Z_ValoreLotto2__c: 
                                          (numLotto==3?offCs.Z_ValoreLotto3__c: null)));
            
            this.prodFamEdit            = prodFamEdit;
            
            Decimal dMarg               = (numLotto==0?rigaOff.Z_Margine__c:
                                          (numLotto==1?rigaOff.Z_MargineLotto1__c: 
                                          (numLotto==2?rigaOff.Z_MargineLotto2__c: 
                                          (numLotto==3?rigaOff.Z_MargineLotto3__c: null))));
            
            fakeObjMargine              = new Z_FakeObject__c(Z_Num3Int2Dec__c=dMarg);
            
            rigaOff.Z_Quantity__c       = (numLotto==0?rigaOff.Z_Quantity__c:
                                          (numLotto==1?rigaOff.Z_Quantity__c: 
                                          (numLotto==2?rigaOff.Z_QuantityLotto2__c: 
                                          (numLotto==3?rigaOff.Z_QuantityLotto3__c: null))));
            
            rigaOff.Z_PrezzoVendita__c = (numLotto==0?rigaOff.Z_PrezzoVendita__c:
                                              (numLotto==1?rigaOff.Z_PrezzoLotto1__c: 
                                              (numLotto==2?rigaOff.Z_PrezzoLotto2__c: 
                                              (numLotto==3?rigaOff.Z_PrezzoLotto3__c: null))));
            
            rigaOff.Z_Costo__c          = (numLotto==0?rigaOff.Z_Costo__c:
                                          (numLotto==1?rigaOff.Z_CostoLotto1__c: 
                                          (numLotto==2?rigaOff.Z_CostoLotto2__c: 
                                          (numLotto==3?rigaOff.Z_CostoLotto3__c: null))));
            
            Decimal dPrezzoGG           = (numLotto==0?rigaOff.Z_PrezzoGG__c:
                                          (numLotto==1?rigaOff.Z_PrezzoGGLotto1__c: 
                                          (numLotto==2?rigaOff.Z_PrezzoGGLotto2__c: 
                                          (numLotto==3?rigaOff.Z_PrezzoGGLotto3__c: null))));
            fakeObjPrezzoGG             = new Z_FakeObject__c(Z_Num14Int4Dec__c=dPrezzoGG);
            
            missingTotPriceGG           = (rigaOff.Z_ListinoGG__c==null || rigaOff.Z_ListinoGG__c<=0);
        }
    }
    
}