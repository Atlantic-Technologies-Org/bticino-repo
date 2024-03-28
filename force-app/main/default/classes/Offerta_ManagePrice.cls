/**
*   Autore:         Francesco Galimberti
*   Data creazione: 06/07/2012
*   Descrizione:    Gestice prezzi e sconti sull'offerta
*   
*   Modifica:       ABorsani: creazione classi custom per gestione sconto e margine
*
**/
public class Offerta_ManagePrice {
    
    public CustOff                      offerta             {get; set;}
    public List<CustGrpOff>             gruppi              {get; set;}
    public List<Util_OffertaManageCalcoli.CustGrpComm>  listGrpComm         {get; set;}
    public UserPermission__c            userPermission      {get; set;}
    public transient Schema.FieldSet    fsGrp               {get; set;}
    
    public boolean manageMargine                            {get; set;}     
    public Z_VisibilitaCampiPrevSistema__c  fieldVisible    {get; set;}
    
    public Map<String,boolean> mapProdFamilyEditable        {get; set;}
    public Decimal             margineOff                   {get; set;}
    
    Set<String> setProdFamiliesEditable;
    
    public String               selectedVal         {get; set;}
    public List<SelectOption>   listSelOpt          {get; set;}
    
    public boolean              isActiveLevelProd       {get; set;}
    public boolean              isActiveLevelGruppo     {get; set;}
    public boolean              isActiveLevelOfferta    {get; set;}
    
    public Id                   selGrpId                {get; set;}
    
    public Enum Choice         {Prodotto, Gruppo, Offerta}
    public Enum Propagazione   {Sconto, Margine}
    String idOfferta;
    
    integer scaleSconto         = Z_RigaOfferta__c.Z_Sconto__c.getDescribe().getScale();
    integer scaleMargine        = Z_RigaOfferta__c.Z_Margine__c.getDescribe().getScale();
    integer scaleQuantity       = Z_RigaOfferta__c.Z_Quantity__c.getDescribe().getScale();
    integer scalePrVend         = Z_RigaOfferta__c.Z_PrezzoVendita__c.getDescribe().getScale();
    integer scalePrList         = Z_RigaOfferta__c.Z_PrezzoListino__c.getDescribe().getScale();
    integer scalePrListFisso    = Z_RigaOfferta__c.Z_PrezzoListinoFisso__c.getDescribe().getScale();
    integer scalePrUnitVar      = Z_RigaOfferta__c.Z_PrezzoUnitarioVariabile__c.getDescribe().getScale();
    //04/10/2016:ABorsani:aggiunta istruzione
    integer scaleQtaMinAcq      = Z_RigaOfferta__c.Z_QtaMinAcq__c.getDescribe().getScale();
        
    public boolean      isValidOff  {get; set;}
    
    public boolean isEstero {get; set;}
    
    public Offerta_ManagePrice(){

        try{
            
            isValidOff          = true;
            idOfferta           = ApexPages.currentPage().getParameters().get('idOfferta');
            userPermission      = UserPermission__c.getInstance();
            fieldVisible        = new Z_VisibilitaCampiPrevSistema__c();
            manageMargine       = false;
            
                
            isActiveLevelProd = true;
            isActiveLevelGruppo = false;
            isActiveLevelOfferta = false;
            listSelOpt = new List<SelectOption>();
            listSelOpt.add(new SelectOption(''+Choice.Prodotto,'Prodotto'));
            listSelOpt.add(new SelectOption(''+Choice.Gruppo,'Gruppo'));
            listSelOpt.add(new SelectOption(''+Choice.Offerta,'Offerta'));
            selectedVal = ''+Choice.Prodotto;
                
            //************ DETERMINAZIONE FAMIGLIE PRODOTTO MODIFICABILI - Inizio
            mapProdFamilyEditable = new Map<String,boolean>();
            setProdFamiliesEditable = new Set<String>();
            
            //Determino le famiglie modificabili tramite custom setting
            if(userPermission.ProductFamiliesEditable__c!=null)
                for(String family: userPermission.ProductFamiliesEditable__c.split(','))
                    setProdFamiliesEditable.add(family.trim());
                        
           //************ DETERMINAZIONE FAMIGLIE PRODOTTO MODIFICABILI - Fine
            
            loadOffertaGrpRighe();
            
            isEstero = (offerta.off.Z_Tipo__c==Cost.RP_SISTEMA_CATALOGO_ESTERO);
            
        }catch(Exception e){
            
            isValidOff = false;
            SystemMessage.messageError(SystemMessage.getWellFormedMessage(e));
        }
    }
    
    public PageReference esci(){
        
        return (offerta!=null? new PageReference('/'+offerta.off.Id): 
                                new ApexPages.Standardcontroller(new Z_Offerta__c()).cancel());
    }
    
    boolean checkStatoOfferta(){
        
        boolean retVal = true;
        try{
            
            Z_Offerta__c tmpOff = [select id,Z_Stato__c 
                                  from Z_Offerta__c
                                  where id=:idOfferta];
            
            /*          
            if(tmpOff.Z_Stato__c!=Cost.OFFERTA_STAGE_InLavorazione){
                    
                isValidOff = false;
                SystemMessage.messageWarning('E\' possibile operare quando lo stato corrisponde a ['+Cost.OFFERTA_STAGE_InLavorazione+']. Stato attuale:['+offerta.off.Z_Stato__c+']');
                retVal = false;
            }else
                isValidOff = true;
            */
            
            if (tmpOff.Z_Stato__c == Cost.OFFERTA_STAGE_InLavorazione || tmpOff.Z_Stato__c == Cost.OFFERTA_STAGE_ELABORATA) {
                isValidOff = true;
            } else {
                isValidOff = false;
                SystemMessage.messageWarning('E\' possibile operare quando lo stato corrisponde a ['+Cost.OFFERTA_STAGE_InLavorazione+'] o ['+Cost.OFFERTA_STAGE_ELABORATA+']. Stato attuale:['+offerta.off.Z_Stato__c+']');
                retVal = false;
            }
            
        }catch(Exception e){
            
            isValidOff = false;
            ApexPages.addMessages(e);
            retVal = false;
        }
            
        return retVal;
    } 
    
    //07/02/2013:ABorsani:imposta sulle righe del gruppo il valore specificato
    public void applicaManodopera(){
        
        if(checkStatoOfferta()){
            
            //Identifico il gruppo da aggiornare
            CustGrpOff tmpCustGrpOff = detectCurrentGroup();
            
            if(tmpCustGrpOff!=null){
                
                //Ricavo il valore da applicare formattandolo per i valori decimali
                Decimal costoManodoperaSTC = tmpCustGrpOff.fakeObjCostoManQMC.Z_Num14Int4Dec__c!=null?tmpCustGrpOff.fakeObjCostoManQMC.Z_Num14Int4Dec__c:0;
                
                //Applico il valore sulle righe del gruppo
                List<Z_RigaOfferta__c> listRigaOff = new List<Z_RigaOfferta__c>();
                
                for(Z_RigaOfferta__c rigaOff: [select id, Z_CostoManodoperaSTC__c
                                                from Z_RigaOfferta__c
                                                where Z_GruppOfferta__c = :tmpCustGrpOff.grpOff.Id]){
    
                    rigaOff.Z_CostoManodoperaSTC__c = costoManodoperaSTC;   
                    listRigaOff.add(rigaOff);                                   
                } //for(Z_RigaOfferta__c rigaOff:
    
                if(!listRigaOff.isEmpty())
                    update listRigaOff;         
                
                system.debug('$$$ listRigaOff '+listRigaOff);
                
            } //if(tmpCustGrpOff!=null)
            
            //Ricarico il risultato a video
            loadOffertaGrpRighe();
        }
    }
    
    public void applicaMargGG(){
        
        if(checkStatoOfferta()){
            
            //Identifico il gruppo da aggiornare
            CustGrpOff tmpCustGrpOff = detectCurrentGroup();
            
            if(tmpCustGrpOff!=null){
                                
                //Applico il valore sulle righe del gruppo
                List<Z_RigaOfferta__c> listRigaOff = new List<Z_RigaOfferta__c>();
                
                for(Z_RigaOfferta__c rigaOff: [select id, Z_MargineMedioGG__c
                                                from Z_RigaOfferta__c
                                                where Z_GruppOfferta__c = :tmpCustGrpOff.grpOff.Id]){
    
                    rigaOff.Z_MargineMedioGG__c = tmpCustGrpOff.fakeObjMargGG.Z_Num3Int2Dec__c; 
                    listRigaOff.add(rigaOff);                                   
                } //for(Z_RigaOfferta__c rigaOff:
    
                if(!listRigaOff.isEmpty())
                    update listRigaOff;         
                
                system.debug('$$$ listRigaOff '+listRigaOff);
                
            } //if(tmpCustGrpOff!=null)
            
            //Ricarico il risultato a video
            loadOffertaGrpRighe();
            
        }
    }
    
    /**** Ricalcolo prezzo vendita (Z_PrezzoVendita__c) partendo dal prezzo GG
    
        prezzo GG = Z_PrezzoVendita__c *(1- Z_MargineMedioGG__c)
        
        sconto GG = (Z_ListinoGG__c-Z_PrezzoGG__c)/ Z_ListinoGG__c
        sconto GG*Z_ListinoGG__c = (Z_ListinoGG__c-Z_PrezzoGG__c)
        -sconto GG*Z_ListinoGG__c + Z_ListinoGG__c  = Z_PrezzoGG__c
        Z_PrezzoGG__c = Z_ListinoGG__c *  (1- sconto GG)
        
        Z_PrezzoVendita__c = prezzo GG/(1- Z_MargineMedioGG__c)
        prezzo GG = Z_PrezzoVendita__c *(1- Z_MargineMedioGG__c)
        
        prezzo GG = Z_PrezzoVendita__c *(1- Z_MargineMedioGG__c)
        (Z_ListinoGG__c *  (1- sconto GG)) = = Z_PrezzoVendita__c *(1- Z_MargineMedioGG__c)
        Z_PrezzoVendita__c = (Z_ListinoGG__c *  (1- sconto GG))/(1- Z_MargineMedioGG__c)
        
        Ricalcolo sconto installatore
        sconto installatore(cioè Z_Sconto__c) = Z_PrezzoListino__c- Z_PrezzoVendita__c / Z_PrezzoListino__c
    
        Marg medio GG = 1-Costo/(Listino GG * (1-Sconto GG))
        
    
     ****/
    public void applicaScontoGG(){
        
        try{
            if(checkStatoOfferta()){
                
                //Identifico il gruppo da aggiornare
                CustGrpOff tmpCustGrpOff = detectCurrentGroup();
                
                if(tmpCustGrpOff!=null){
                    
                    //Ricavo il valore da applicare formattandolo per i valori decimali
                    Decimal scontoGG = tmpCustGrpOff.fakeObjScontoGG.Z_Num3Int2Dec__c!=null?tmpCustGrpOff.fakeObjScontoGG.Z_Num3Int2Dec__c/100:0;
                    system.debug('$$$ scontoGG '+scontoGG);
                    
                    //Applico il valore sulle righe del gruppo
                    List<Z_RigaOfferta__c> listRigaOff = new List<Z_RigaOfferta__c>();
                    
                    //«Prezzo GG» = «Costo PDB» /(1-Margine)
                    
                    decimal margGG, prVend, scontoInst, prListGG, costoTot, prGG, margMedGG, prListInst;
                    for(Z_RigaOfferta__c rigaOff: [select id, Z_MargineMedioGG__c, Z_PrezzoVendita__c, Z_PrezzoGG__c,
                                                        Z_ListinoGG__c, Z_PrezzoListino__c, Z_Sconto__c, Z_CostoUnitarioTotale__c
                                                    from Z_RigaOfferta__c
                                                    where Z_GruppOfferta__c = :tmpCustGrpOff.grpOff.Id]){
                        
                        //Imposto il margine medio GG sulla base dello sconto GG
                        prListGG    = Util_Decimal.getFieldValue(rigaOff.Z_ListinoGG__c);
                        costoTot    = Util_Decimal.getFieldValue(rigaOff.Z_CostoUnitarioTotale__c);
                        margMedGG   = Util_Decimal.getFieldValue(rigaOff.Z_MargineMedioGG__c);
                        prListInst  = Util_Decimal.getFieldValue(rigaOff.Z_PrezzoListino__c);
                        system.debug('$$$ prListGG '+prListGG+' - costoTot '+costoTot);
                        
                        //«Prezzo GG» = "Listino GG" * (1-ScontoGG)
                        prGG = scontoGG!=1? prListGG * (1- scontoGG): 0;
                        
                        //«Margine (bticino)»=1-«Costo PDB»/«Prezzo GG»
                        margGG = (prGG!=0? 1- (costoTot/prGG):0);
                        
                        //«Prezzo» (prezzo netto installatore) = «Prezzo GG» /(1- «Marginalità media GG»)
                        prVend = prGG/(1-(margMedGG/100));
                        
                        //«Sconto %» (sconto installatore) = 1 – «Prezzo»/«Listino (RR)»
                        scontoInst = prListInst!=0? (1- prVend/prListInst)*100 : 0;
                        
                        system.debug('$$$ margGG '+margGG+' - prVend '+prVend+' - scontoInst '+scontoInst);
                        prVend      = (prVend.scale()>scalePrVend)? prVend.setScale(scalePrVend,RoundingMode.HALF_UP): prVend;
                        scontoInst  = (scontoInst.scale()>scaleSconto)? scontoInst.setScale(scaleSconto,RoundingMode.HALF_UP): scontoInst;
                        
                        rigaOff.Z_PrezzoVendita__c  = prVend;
                        rigaOff.Z_Sconto__c         = scontoInst;
                        listRigaOff.add(rigaOff);                                   
                    } //for(Z_RigaOfferta__c rigaOff:
        
                    if(!listRigaOff.isEmpty())
                        update listRigaOff;         
                    
                    system.debug('$$$ listRigaOff '+listRigaOff);
                    
                } //if(tmpCustGrpOff!=null)
                
                //Ricarico il risultato a video
                loadOffertaGrpRighe();
            }
            
        }catch(Exception e){
            
            SystemMessage.messageError(e);
        }
    }
    
    public void aggiornaPrezziDaTestata(){
    
        if(checkStatoOfferta()){
            //06/02/2013:ABorsani: in base al flag "Vendita Diretta" della Richiesta Preventivo
            //boolean isVenditaDiretta = offerta.off.Z_Richiesta_Preventivo__r.Z_VenditaDiretta__c; /*Dario Buitta 2023-09-08 Pulizia
            
            Decimal disc;
            Decimal price;
            Decimal margine;
            
            //Verifico se l'utente possa modificare lo sconto per capire
            // se si possa utilizzare lo sconto indicato sulla pagina oppure
            // se deve essere determinato dal prezzo di vendita
        
            if(userPermission.ModificaScontoPrevSist__c && userPermission.ModificaMarginePrevSist__c){
                
                //Controllo il valore della picklist
                if(offerta.selProp==Propagazione.Sconto.name()){
                    
                    //Propago lo sconto dappertutto
                    
                    disc= offerta.fakeObjSconto.Z_Num3Int2Dec__c!=null? offerta.fakeObjSconto.Z_Num3Int2Dec__c : 0; //offerta.sconto;
                    if(disc.scale()>scaleSconto)
                        disc = disc.setScale(scaleSconto,RoundingMode.HALF_UP);
                    disc = disc/100;
                    
                    AggiornaRigheOff(price,disc);
                
                }else{
                    
                    //17/10/2013:ABorsani: rimosso controllo mancanza costo
                    //if(!offerta.missingCost){
                        
                        //Propago il margine dappertutto
                        margine =  offerta.fakeObjMargine.Z_Num3Int2Dec__c!=null? offerta.fakeObjMargine.Z_Num3Int2Dec__c : 0; //offerta.margine;
                        if(margine.scale()>scaleMargine)
                            margine = margine.setScale(scaleMargine,RoundingMode.HALF_UP);
                        margine = margine/100;
                        
                        AggiornaRigheOffMargine(margine);
                    //}
                }
                    
                
            }else
                if(userPermission.ModificaScontoPrevSist__c && !userPermission.ModificaMarginePrevSist__c){
                
                //Propago lo sconto dappertutto
                
                disc= offerta.fakeObjSconto.Z_Num3Int2Dec__c!=null? offerta.fakeObjSconto.Z_Num3Int2Dec__c : 0;//offerta.sconto;
                if(disc.scale()>scaleSconto)
                    disc = disc.setScale(scaleSconto,RoundingMode.HALF_UP);
                disc = disc/100;
                
                AggiornaRigheOff(price,disc);
                
                }else
                    if(!userPermission.ModificaScontoPrevSist__c && userPermission.ModificaMarginePrevSist__c){
                    
                         if(!offerta.missingCost){
                            //Propago il margine dappertutto
                            margine = offerta.fakeObjMargine.Z_Num3Int2Dec__c!=null? offerta.fakeObjMargine.Z_Num3Int2Dec__c : 0;//offerta.margine;
                            if(margine.scale()>scaleMargine)
                                margine = margine.setScale(scaleMargine,RoundingMode.HALF_UP);
                            margine = margine/100;
                            
                            AggiornaRigheOffMargine(margine);
                         }
                    
                } //if(!userPermission.ModificaScontoPrevSist__c && userPermission.ModificaMarginePrevSist__c)
                else{
                    
                    //Nessuna modifica impostata: calcolo lo sconto perché i campi essendo i lettura non vengono passati alla pagina
                    
                    //Propago lo sconto dappertutto
    
                    if(offerta.fakeObjTotList.Z_Num14Int4Dec__c==null || offerta.fakeObjTotList.Z_Num14Int4Dec__c==0 || 
                      offerta.fakeObjTotVend.Z_Num14Int4Dec__c==null ||  offerta.fakeObjTotVend.Z_Num14Int4Dec__c==0)//.TotVend==0)
                        disc = 0;
                    else
                        //disc = ((offerta.off.Z_TotaleListino__c - offerta.totVend)/ offerta.off.Z_TotaleListino__c)*100;    //offerta.totVend
                        disc = (offerta.fakeObjTotList.Z_Num14Int4Dec__c - offerta.fakeObjTotVend.Z_Num14Int4Dec__c)/ offerta.fakeObjTotList.Z_Num14Int4Dec__c;
                        
                    //12/11/2013:ABorsani: creato metodo per arrotondamento
                    disc = Offerta_Utils.arrotondaSconto(disc, scaleSconto);
                    
                    AggiornaRigheOff(price,disc);
                    
                }
            
            loadOffertaGrpRighe();
        }
    }
    
    public void aggiornaPrezziDaGruppo(){
    
        if(checkStatoOfferta()){
            
        
            //Identifico il gruppo da aggiornare
            CustGrpOff tmpCustGrpOff = detectCurrentGroup();
            
            if(tmpCustGrpOff!=null){
                
                Decimal disc;
                Decimal price;
                Decimal margine;
                
                system.debug('$$$ userPermission.ModificaScontoGrp__c '+userPermission.ModificaScontoGrp__c+' - userPermission.ModificaMargineGrp__c '+userPermission.ModificaMargineGrp__c);
                //Verifico se l'utente possa modificare lo sconto per capire
                // se si possa utilizzare lo sconto indicato sulla pagina oppure
                // se deve essere determinato dal prezzo di vendita
                if(userPermission.ModificaScontoGrp__c && userPermission.ModificaMargineGrp__c){
                    
                    //Controllo il valore della picklist
                    if(tmpCustGrpOff.selProp==Propagazione.Sconto.name()){
                    
                        //Propago lo sconto dappertutto
                        disc= tmpCustGrpOff.fakeObjSconto.Z_Num3Int2Dec__c!=null? tmpCustGrpOff.fakeObjSconto.Z_Num3Int2Dec__c : 0;//tmpCustGrpOff.sconto;
                        if(disc.scale()>scaleSconto)
                            disc = disc.setScale(scaleSconto,RoundingMode.HALF_UP);
                        disc = disc/100;
                        
                        AggiornaRigheOff(price,disc);
                        
                    }else{
                        
                        //17/10/2013:ABorsani: si rimuove il controllo sul costo
                        //if(!tmpCustGrpOff.missingCost){
                            //Propago il margine dappertutto
                            margine = tmpCustGrpOff.fakeObjMargine.Z_Num3Int2Dec__c!=null? tmpCustGrpOff.fakeObjMargine.Z_Num3Int2Dec__c : 0;//tmpCustGrpOff.margine;
                            
                            system.debug('$$$ margine '+margine);
                            if(margine.scale()>scaleMargine)
                                margine = margine.setScale(scaleMargine,RoundingMode.HALF_UP);
                            margine = margine/100;
                            
                            AggiornaRigheOffMargine(margine);
                        //}
                    }
                    
                }else
                    if(userPermission.ModificaScontoGrp__c && !userPermission.ModificaMargineGrp__c){
                    
                        //Propago lo sconto dappertutto
                        
                        disc= tmpCustGrpOff.fakeObjSconto.Z_Num3Int2Dec__c!=null? tmpCustGrpOff.fakeObjSconto.Z_Num3Int2Dec__c : 0;//tmpCustGrpOff.sconto;
                        if(disc.scale()>scaleSconto)
                            disc = disc.setScale(scaleSconto,RoundingMode.HALF_UP);
                        disc = disc/100;
                        
                        AggiornaRigheOff(price,disc);
                        
                    }else
                        if(!userPermission.ModificaScontoGrp__c && userPermission.ModificaMargineGrp__c){
                        
                            if(!tmpCustGrpOff.missingCost){
                                //Calcolo lo sconto e lo propago
                                
                                price = tmpCustGrpOff.fakeObjTotVend.Z_Num14Int4Dec__c!=null? tmpCustGrpOff.fakeObjTotVend.Z_Num14Int4Dec__c : 0;//tmpCustGrpOff.totVend;
                                
                                //Propago il margine dappertutto
                                margine = tmpCustGrpOff.margine;
                                if(margine.scale()>scaleMargine)
                                    margine = margine.setScale(scaleMargine,RoundingMode.HALF_UP);
                                margine = margine/100;
                                
                                AggiornaRigheOffMargine(margine);
                            }
                    
                        } //if(!userPermission.ModificaScontoGrp__c && userPermission.ModificaMargineGrp__c)
                        else{
                            
                            //Nessuna modifica impostata: calcolo lo sconto perché i campi essendo i lettura non vengono passati alla pagina
                            
                            //Propago lo sconto dappertutto
                        
                            //if(tmpCustGrpOff.grpOff.Z_TotaleListino__c==0 || tmpCustGrpOff.TotVend==0)
                            //    disc = 0;
                            //else
                            //    disc = ((tmpCustGrpOff.grpOff.Z_TotaleListino__c - tmpCustGrpOff.totVend)/ tmpCustGrpOff.grpOff.Z_TotaleListino__c)*100;
                            
                            if(tmpCustGrpOff.fakeObjTotList.Z_Num14Int4Dec__c==null || tmpCustGrpOff.fakeObjTotList.Z_Num14Int4Dec__c==0 || 
                                tmpCustGrpOff.fakeObjTotVend.Z_Num14Int4Dec__c==null || tmpCustGrpOff.fakeObjTotVend.Z_Num14Int4Dec__c==0)
                                disc = 0;
                            else
                                disc = (tmpCustGrpOff.fakeObjTotList.Z_Num14Int4Dec__c-tmpCustGrpOff.fakeObjTotVend.Z_Num14Int4Dec__c)/tmpCustGrpOff.fakeObjTotList.Z_Num14Int4Dec__c;
                        
                            //12/11/2013:ABorsani: creato metodo per arrotondamento
                            disc = Offerta_Utils.arrotondaSconto(disc, scaleSconto);
                            
                            AggiornaRigheOff(price,disc);
                        }
                
                loadOffertaGrpRighe();
                
            } //if(tmpCustGrpOff!=null)   
        }
    }
    
    void AggiornaRigheOff(Decimal price, Decimal disc){
        
        system.debug('$$$ selGrpId '+selGrpId+ ' - disc '+disc+' - price '+price);
        //Recupero le righe dell'offerta
        List<Z_RigaOfferta__c> listRigheOff = 
                                        selGrpId==null?
                                            [select id, Z_Sconto__c, Z_PrezzoVendita__c,Z_PrezzoListino__c 
                                             from Z_RigaOfferta__c 
                                             where Z_Offerta__c=:idOfferta for update]
                                        :
                                            [select id, Z_Sconto__c, Z_PrezzoVendita__c,Z_PrezzoListino__c 
                                             from Z_RigaOfferta__c 
                                             where Z_Offerta__c=:idOfferta and Z_GruppOfferta__c=:selGrpId for update];
        
        List<Z_RigaOfferta__c> listToUpd = new List<Z_RigaOfferta__c>();
        Z_RigaOfferta__c tmpRigaOff; 
                                          
        //Calcolo il prezzo di vendita di ogni riga e imposto lo sconto impostato dalla pagina
        for(Z_RigaOfferta__c rigaOff : listRigheOff){
        
            price = -(disc * rigaOff.Z_PrezzoListino__c - rigaOff.Z_PrezzoListino__c);
            
            tmpRigaOff = new Z_RigaOfferta__c(Id= rigaOff.Id);
            
            if(price.scale()>scalePrVend)
                tmpRigaOff.Z_PrezzoVendita__c = price.setScale(scalePrVend,RoundingMode.HALF_UP);
            else
                tmpRigaOff.Z_PrezzoVendita__c = price;  
                
            tmpRigaOff.Z_Sconto__c = disc *100;
            
            listToUpd.add(tmpRigaOff);
        }
        
        if(!listToUpd.isEmpty())
            update listToUpd;
        
        if(selGrpId!=null)
            selGrpId=null;
    }
    
    void AggiornaRigheOffMargine(Decimal margine){
        
        //07/02/2013:ABorsani: in base al flag "Vendita Diretta" della Richiesta Preventivo
        //boolean isVenditaDiretta = offerta.off.Z_Richiesta_Preventivo__r.Z_VenditaDiretta__c; /*Dario Buitta 2023-09-08 Pulizia
        
        Decimal disc, price;
        
        system.debug('$$$ margine '+margine);
        //Recupero le righe dell'offerta
        List<Z_RigaOfferta__c> listRigheOff = 
                                        selGrpId==null?
                                            [select id, Z_Sconto__c, Z_PrezzoVendita__c,Z_PrezzoListino__c, Z_Costo__c, Z_MargineMedioGG__c, Z_CostoUnitarioTotale__c 
                                             from Z_RigaOfferta__c 
                                             where Z_Offerta__c=:idOfferta for update]
                                        :
                                            [select id, Z_Sconto__c, Z_PrezzoVendita__c,Z_PrezzoListino__c, Z_Costo__c, Z_MargineMedioGG__c, Z_CostoUnitarioTotale__c
                                             from Z_RigaOfferta__c 
                                             where Z_Offerta__c=:idOfferta and Z_GruppOfferta__c=:selGrpId for update];
        
        List<Z_RigaOfferta__c> listToUpd = new List<Z_RigaOfferta__c>();
        Z_RigaOfferta__c tmpRigaOff;     
                
        Decimal costo;
        
        //Calcolo il prezzo di vendita e lo sconto di ogni riga
        for(Z_RigaOfferta__c rigaOff : listRigheOff){
        
            costo = rigaOff.Z_CostoUnitarioTotale__c;

            /*Dario Buitta 2023-09-08 Pulizia
            if(isVenditaDiretta)
                price = costo /(1-margine);
            else{*/
                
                Decimal denominatore = (1-(rigaOff.Z_MargineMedioGG__c/100));
                Decimal margT = (1-margine);
                price = (costo /margT)/ denominatore;
            
                //system.debug('$$$ rigaOff.Z_Costo__c '+rigaOff.Z_Costo__c+' - margT '+margT+' - denominatore '+denominatore);
            //} /*Dario Buitta 2023-09-08 Pulizia
            
            tmpRigaOff = new Z_RigaOfferta__c(Id= rigaOff.Id);
            
            if(price.scale()>scalePrVend)
                tmpRigaOff.Z_PrezzoVendita__c = price.setScale(scalePrVend,RoundingMode.HALF_UP);
            else
                tmpRigaOff.Z_PrezzoVendita__c = price;  
            
            system.debug('$$$ rigaOff.Z_PrezzoListino__c '+rigaOff.Z_PrezzoListino__c + ' - price '+price+
                            ' - rigaOff.Z_Costo__c '+rigaOff.Z_Costo__c+' - margine '+margine+
                            ' - rigaOff.Z_MargineMedioGG__c '+rigaOff.Z_MargineMedioGG__c);
            
            if(rigaOff.Z_PrezzoListino__c==0)
                disc = 0;
            else{
                disc = (rigaOff.Z_PrezzoListino__c - price)/rigaOff.Z_PrezzoListino__c;
                
                //12/11/2013:ABorsani: creato metodo per arrotondamento
                disc = Offerta_Utils.arrotondaSconto(disc, scaleSconto);
            }
                
            tmpRigaOff.Z_Sconto__c = disc *100;
            
            system.debug('$$$ tmpRigaOff '+tmpRigaOff);
            
            listToUpd.add(tmpRigaOff);
        }
        
        if(!listToUpd.isEmpty())
            update listToUpd;
        
        if(selGrpId!=null)
            selGrpId=null;
    }
    
    //Salva le righe dell'offerta e gli eventuali prodotti di commissioning
    public PageReference salva(){
        
        PageReference pagina;
        Savepoint sp;
        
        try{
            
            if(checkStatoOfferta()){
                
            
                //Recupero i campi presenti nell'eventuale fieldSet per comporre la query dinamica
                String queryOff = 'Select Id';// Z_NoteCliente__c,';
                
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
                //List<Z_Offerta__c> tmpOff = [select id from Z_Offerta__c where id=:idOfferta for update];
                List<Z_Offerta__c> tmpOff = Database.query(queryOff);
                
                //Valorizzo i campi con i valori presenti sull'eventuale fieldSet
                sObject sObjOff = (sObject) tmpOff[0];
                for(String field: listFsmNameOff)   
                    sObjOff.put(field,offerta.off.get(field));
                
                List<Z_RigaOfferta__c> righeToUpdate =  new List<Z_RigaOfferta__c>();
                Decimal price,disc;
                
                List<Z_Gruppo_offerta__c> listGrp   = new List<Z_Gruppo_offerta__c>();
                
                //06/02/2013:ABorsani: in base al flag "Vendita Diretta" della Richiesta Preventivo
                //boolean isVenditaDiretta = offerta.off.Z_Richiesta_Preventivo__r.Z_VenditaDiretta__c; /*Dario Buitta 2023-09-08 Pulizia
            
                //Verifico la visibilità della componente variabile
                boolean useVarCost = Z_RigaOfferta__c.Z_PrezzoUnitarioVariabile__c.getDescribe().isAccessible() && fieldVisible.Z_PrezzoUnitarioVariabile__c;
                
                system.debug('$$$ useVarCost '+useVarCost);
                boolean prVend_Accessible       = Z_RigaOfferta__c.Z_PrezzoVendita__c.getDescribe().isAccessible();
                boolean dimA_Accessible         = Z_RigaOfferta__c.Z_DimA__c.getDescribe().isAccessible();
                boolean dimB_Accessible         = Z_RigaOfferta__c.Z_DimB__c.getDescribe().isAccessible();
                boolean dimC_Accessible         = Z_RigaOfferta__c.Z_DimC__c.getDescribe().isAccessible();
                boolean dimU_Accessible         = Z_RigaOfferta__c.Z_DimU__c.getDescribe().isAccessible();
                boolean numFin_Accessible       = Z_RigaOfferta__c.Z_NumFinestre__c.getDescribe().isAccessible();
                boolean prFisso_Accessible      = Z_RigaOfferta__c.Z_PrezzoListinoFisso__c.getDescribe().isAccessible();
                boolean prUnitVar_Accessible    = Z_RigaOfferta__c.Z_PrezzoUnitarioVariabile__c.getDescribe().isAccessible(); 
                boolean costoFisso_Accessible   = Z_RigaOfferta__c.Z_Costo__c.getDescribe().isAccessible();
                boolean costoUdm_Accessible     = Z_RigaOfferta__c.Z_CostoUdM__c.getDescribe().isAccessible();
                boolean descrTradotta_Accessible = Z_RigaOfferta__c.Z_DescrTradotta__c.getDescribe().isAccessible();
                boolean PDBAccess               = Z_RigaOfferta__c.Z_Costo_PDB__c.getDescribe().isAccessible();
                boolean PDBGrpAccess            = Z_RigaOfferta__c.Z_Costo_PDB_Group__c.getDescribe().isAccessible();
                //04/10/2016:ABorsani:aggiunta variabile
                boolean qtaMinAcqAccess         = Z_RigaOfferta__c.Z_QtaMinAcq__c.getDescribe().isAccessible();
    
                if(Z_RigaOfferta__c.Z_PrezzoVendita__c.getDescribe().isAccessible() && fieldVisible.Z_PrezzoVendita__c &&
                    !(Z_RigaOfferta__c.Z_Sconto__c.getDescribe().isAccessible() && fieldVisible.Z_Sconto__c)){  //Eseguito quando il prezzo di vendita è accessibile ma non lo sconto
                    
                    List<Z_RigaOfferta__c> listToUpd = new List<Z_RigaOfferta__c>();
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
                    
                    Z_Gruppo_offerta__c grpOff;
                    sObject sObjGrp;
                    
                    for(CustGrpOff custGruppo: gruppi){
                        
                        if(custGruppo.fsGrpFields!=null && !custGruppo.fsGrpFields.isEmpty()){
                            tmpGrpOff = custGruppo.grpOff;
                            
                            grpOff = new Z_Gruppo_offerta__c(Id= tmpGrpOff.Id);
                            
                            //Valorizzo i campi con i valori presenti sull'eventuale fieldSet
                            sObjGrp = (sObject) grpOff;
                            for(String field: listFsmNameGrp)   
                                sObjGrp.put(field,tmpGrpOff.get(field));
                                    
                            system.debug('$$$ grpOff '+grpOff);
                            
                            listGrp.add(grpOff);
                        } //if(custGruppo.fsGrpFields!=null && !custGruppo.fsGrpFields.isEmpty())
                        
                        system.debug('$$$ gruppo '+custGruppo.grpOff.Name);
                        
                        for(CustRigaoff custRiga: custGruppo.listRigaOff){
                            
                            rigaOff = custRiga.rigaOff;
                            
                            rigaToUpd = new Z_RigaOfferta__c(Id= rigaOff.Id);
                            
                            //***** Salvataggio valori visibili all'utente ****
                            
                            //04/10/2016:ABorsani:aggiunto campo Z_QtaMinAcq__c
                            if(qtaMinAcqAccess && fieldVisible.Z_QtaMinAcq__c)
                                rigaToUpd.Z_QtaMinAcq__c = (rigaOff.Z_QtaMinAcq__c==null? 0: 
                                                                rigaOff.Z_QtaMinAcq__c.setScale(scaleQuantity,RoundingMode.HALF_UP)
                                                            );

                            if(prVend_Accessible && fieldVisible.Z_Quantita__c){
                                
                                if(rigaOff.Z_Quantity__c==null)
                                    rigaOff.Z_Quantity__c=0;
                                    
                                if(rigaOff.Z_Quantity__c.scale()>scaleQuantity)
                                    rigaOff.Z_Quantity__c = rigaOff.Z_Quantity__c.setScale(scaleQuantity,RoundingMode.HALF_UP);
                                
                                rigaToUpd.Z_Quantity__c = rigaOff.Z_Quantity__c;
                            }
                            
                            if(descrTradotta_Accessible && fieldVisible.Z_DescrTradotta__c && isActiveLevelProd)
                                rigaToUpd.Z_DescrTradotta__c = rigaOff.Z_DescrTradotta__c;
                            
                            if(dimA_Accessible && fieldVisible.Z_DimA__c && isActiveLevelProd){
                                
                                rigaToUpd.Z_DimA__c = rigaOff.Z_DimA__c;
                                
                                if(rigaToUpd.Z_DimA__c==null){
                                    rigaToUpd.Z_DimA__c = 0;
                                    rigaOff.Z_DimA__c   = 0;    
                                }
                            }
                            
                            if(dimB_Accessible && fieldVisible.Z_DimB__c && isActiveLevelProd){
                                rigaToUpd.Z_DimB__c = rigaOff.Z_DimB__c;
                                
                                if(rigaToUpd.Z_DimB__c==null){
                                    rigaToUpd.Z_DimB__c = 0;
                                    rigaOff.Z_DimB__c   = 0;
                                }
                            }
                            
                            if(dimC_Accessible && fieldVisible.Z_DimC__c && isActiveLevelProd){
                                rigaToUpd.Z_DimC__c = rigaOff.Z_DimC__c;
                                
                                if(rigaToUpd.Z_DimC__c==null){
                                    rigaToUpd.Z_DimC__c = 0;
                                    rigaOff.Z_DimC__c   = 0;  
                                }  
                            }
                            
                            if(dimU_Accessible && fieldVisible.Z_DimU__c && isActiveLevelProd){
                                rigaToUpd.Z_DimU__c = rigaOff.Z_DimU__c;
                            
                                if(rigaToUpd.Z_DimU__c==null){
                                    rigaToUpd.Z_DimU__c = 0;
                                    rigaOff.Z_DimU__c   = 0;    
                                }
                            }
                            
                            if(numFin_Accessible && fieldVisible.Z_NumFinestre__c && isActiveLevelProd){
                                rigaToUpd.Z_NumFinestre__c = rigaOff.Z_NumFinestre__c;
                            
                                if(rigaToUpd.Z_NumFinestre__c==null){
                                    rigaToUpd.Z_NumFinestre__c  = '-';
                                    rigaOff.Z_NumFinestre__c    = '-';  
                                }
                            }
                            
                            if(prFisso_Accessible && fieldVisible.Z_PrezzoListinoFisso__c && isActiveLevelProd)                    
                                //rigaToUpd.Z_PrezzoListinoFisso__c = rigaOff.Z_PrezzoListinoFisso__c;
                                rigaToUpd.Z_PrezzoListinoFisso__c = (custRiga.fakeObjListFisso.Z_Num14Int4Dec__c!=null? custRiga.fakeObjListFisso.Z_Num14Int4Dec__c :0);
                            
                            if(prUnitVar_Accessible && fieldVisible.Z_PrezzoUnitarioVariabile__c && isActiveLevelProd)                          
                                //rigaToUpd.Z_PrezzoUnitarioVariabile__c = rigaOff.Z_PrezzoUnitarioVariabile__c;
                                rigaToUpd.Z_PrezzoUnitarioVariabile__c = (custRiga.fakeObjListVar.Z_Num14Int4Dec__c!=null? custRiga.fakeObjListVar.Z_Num14Int4Dec__c :0);
                            
                            if(costoFisso_Accessible && fieldVisible.Z_CostoFisso__c && custRiga.prodFamEdit && isActiveLevelProd)
                                //rigaToUpd.Z_Costo__c = rigaOff.Z_Costo__c;
                                rigaToUpd.Z_Costo__c = (custRiga.fakeObjCostoFisso.Z_Num14Int4Dec__c!=null? custRiga.fakeObjCostoFisso.Z_Num14Int4Dec__c:0);
                            
                            if(costoUdm_Accessible && fieldVisible.Z_CostoUdM__c && custRiga.prodFamEdit && isActiveLevelProd)
                                //rigaToUpd.Z_CostoUdM__c = rigaOff.Z_CostoUdM__c;                            
                                rigaToUpd.Z_CostoUdM__c = (custRiga.fakeObjCostoVar.Z_Num14Int4Dec__c!=null? custRiga.fakeObjCostoVar.Z_Num14Int4Dec__c:0);
                            
                            //17/05/2016:ABorsani:salavtaggio costo PDB e PDB Group
                            if(PDBAccess && fieldVisible.Z_TotaleCostoPDB__c && custRiga.prodFamEdit && isActiveLevelProd)                         
                                rigaToUpd.Z_Costo_PDB__c = (custRiga.fakeObjCostoPDB.Z_Num14Int4Dec__c!=null? custRiga.fakeObjCostoPDB.Z_Num14Int4Dec__c:0);
                                
                            if(PDBGrpAccess && fieldVisible.Z_TotaleCostoPDBGroup__c && custRiga.prodFamEdit && isActiveLevelProd)                           
                                rigaToUpd.Z_Costo_PDB_Group__c = (custRiga.fakeObjCostoPDBGroup.Z_Num14Int4Dec__c!=null? custRiga.fakeObjCostoPDBGroup.Z_Num14Int4Dec__c:0);
                            //
                            
                            //price = rigaOff.Z_PrezzoVendita__c;
                            price = (custRiga.fakeObjPrVendita.Z_Num14Int4Dec__c!=null? custRiga.fakeObjPrVendita.Z_Num14Int4Dec__c:0);
                            
                            //system.debug('$$$ custRiga.missingTotPriceGG && !isVenditaDiretta '+ (custRiga.missingTotPriceGG && !isVenditaDiretta));
                            //Salvo il prezzo per il grossita solo in caso di vendita con grossista
                            //if(custRiga.missingTotPriceGG && !isVenditaDiretta)
                            //  rigaToUpd.Z_ListinoGG_Fisso__c = (custRiga.fakeObjListGGFisso.Z_Num14Int4Dec__c!=null? custRiga.fakeObjListGGFisso.Z_Num14Int4Dec__c:0);
                            
                            //if(custRiga.missingTotPriceGG && !isVenditaDiretta)
                            //  rigaToUpd.Z_ListinoGG_Var__c = (custRiga.fakeObjListGGVar.Z_Num14Int4Dec__c!=null? custRiga.fakeObjListGGVar.Z_Num14Int4Dec__c:0);
                            //if(!isVenditaDiretta){    /*Dario Buitta 2023-09-08 Pulizia
                                
                                rigaToUpd.Z_ListinoGG_Fisso__c = (custRiga.fakeObjListGGFisso.Z_Num14Int4Dec__c!=null? custRiga.fakeObjListGGFisso.Z_Num14Int4Dec__c:0);
                                rigaToUpd.Z_ListinoGG_Var__c = (custRiga.fakeObjListGGVar.Z_Num14Int4Dec__c!=null? custRiga.fakeObjListGGVar.Z_Num14Int4Dec__c:0);
                                
                                rigaToUpd.Z_ScontoMedioGG__c    = rigaOff.Z_ScontoMedioGG__c;
                                rigaToUpd.Z_ScontoBase__c       = rigaOff.Z_ScontoBase__c; 
                                rigaToUpd.Z_MargineMedioGG__c   = rigaOff.Z_MargineMedioGG__c;
                            //} /*Dario Buitta 2023-09-08 Pulizia
                            
                            
                            //if(price.scale()>scalePrVend)
                            //  price = price.setScale(scalePrVend);
                                
                            //Calcolo lo sconto tenendo conto se sia visibile la componente variabile del prezzo
                            if(!useVarCost){
                            
                                //Decimal prList = rigaOff.Z_PrezzoListino__c;
                                Decimal prList = custRiga.fakeObjTotList.Z_Num14Int4Dec__c;
                                //if(prList.scale()>4)
                                //  prList = prList.setScale(4);
                                
                                //system.debug('$$$ sconto '+rigaOff.Z_Sconto__c+' - pr vend '+rigaOff.Z_PrezzoVendita__c+' - pr list '+rigaOff.Z_PrezzoListino__c);
                                
                                if(prList==0)
                                    disc = 0;
                                else
                                    disc = (prList- price)/prList;
    
                                //12/11/2013:ABorsani: creato metodo per arrotondamento
                                disc = Offerta_Utils.arrotondaSconto(disc, scaleSconto);
                                
                                disc = disc * 100;
                                //system.debug('$$$ disc '+disc+' price '+price);
                                rigaToUpd.Z_Sconto__c = disc;
                                rigaToUpd.Z_PrezzoVendita__c = price.setScale(scalePrVend,RoundingMode.HALF_UP);
                                
                            }else{
                                
                                //Considero la componente variabile per calcolare lo sconto
    
                                //Prezzo fisso
                                Decimal prFisso = rigaOff.Z_PrezzoListinoFisso__c;
                                //if(prFisso.scale()>scalePrList)
                                //  prFisso = prFisso.setScale(scalePrList);
                                
                                //Prezzo variabile
                                Decimal prVar = rigaOff.Z_PrezzoUnitarioVariabile__c;
                                //if(prVar.scale()>scalePrUnitVar)
                                //  prVar = prVar.setScale(scalePrUnitVar);
                                
                                //Totale prezzo listino
                                Decimal prList = prFisso + prVar;
                                
                                //Calcolo lo sconto
                                if(prList==0)
                                    disc = 0;
                                else{
                                    
                                    disc = (prList- price)/prList;
                                    
                                    //12/11/2013:ABorsani: creato metodo per arrotondamento
                                    disc = Offerta_Utils.arrotondaSconto(disc, scaleSconto);
                                        
                                    disc = disc * 100;
                                }
                                        
                                rigaToUpd.Z_PrezzoListinoFisso__c       = prFisso.setScale(scalePrList,RoundingMode.HALF_UP);
                                rigaToUpd.Z_PrezzoUnitarioVariabile__c  = prVar.setScale(scalePrUnitVar,RoundingMode.HALF_UP);
                                rigaToUpd.Z_PrezzoVendita__c            = price.setScale(scalePrVend,RoundingMode.HALF_UP);
                                rigaToUpd.Z_Sconto__c                   = disc;
                                
                                //27/01/2016:ABorsani:aggiunto metodo
                                initFieldsforSave(rigaOff, rigaToUpd, fieldVisible);
                                
                            } //else di if(!useVarCost)
                            
                            system.debug('$$$ rigaToUpd '+rigaToUpd);
                            righeToUpdate.add(rigaToUpd);
                            
                        } //for(CustRigaoff custRiga: custGruppo.listRigaOff)
                            
                            
                    }// for(CustGrpOff custGruppo: gruppi)
                } //if(Z_RigaOfferta__c.Z_PrezzoVendita__c.getDescribe().isAccessible() && fieldVisible.Z_PrezzoVendita__c)
                else{
                        //Lo sconto posso specificarlo a video, pertanto non lo devo calcolare
                
                    Z_RigaOfferta__c rigaOff, tmpRiga;
                    
                    for(CustGrpOff custGruppo: gruppi){
                        
                        system.debug('$$$ gruppo '+custGruppo.grpOff.Name);
                        for(CustRigaoff custRiga: custGruppo.listRigaOff){
                                
                                tmpRiga = new Z_RigaOfferta__c(Id=custRiga.rigaOff.Id);
                                
                                rigaOff = custRiga.rigaOff;
                                
                                system.debug('$$$ sconto '+rigaOff.Z_Sconto__c);
                                //if(rigaOff.Z_PrezzoListinoFisso__c!=null)
                                    //rigaOff.Z_PrezzoListinoFisso__c         = rigaOff.Z_PrezzoListinoFisso__c.setScale(scalePrListFisso,RoundingMode.HALF_UP);
                                    tmpRiga.Z_PrezzoListinoFisso__c = (custRiga.fakeObjListFisso.Z_Num14Int4Dec__c!=null? 
                                                                                    custRiga.fakeObjListFisso.Z_Num14Int4Dec__c.setScale(scalePrListFisso,RoundingMode.HALF_UP) :0);
                                
                                //if(rigaOff.Z_PrezzoUnitarioVariabile__c!=null)
                                    //rigaOff.Z_PrezzoUnitarioVariabile__c    = rigaOff.Z_PrezzoUnitarioVariabile__c.setScale(scalePrUnitVar,RoundingMode.HALF_UP);
                                    tmpRiga.Z_PrezzoUnitarioVariabile__c    = (custRiga.fakeObjListVar.Z_Num14Int4Dec__c!=null? 
                                                                                    custRiga.fakeObjListVar.Z_Num14Int4Dec__c.setScale(scalePrUnitVar,RoundingMode.HALF_UP) :0);
                                
                                //if(rigaOff.Z_PrezzoVendita__c!=null)
                                    tmpRiga.Z_PrezzoVendita__c              = //rigaOff.Z_PrezzoVendita__c.setScale(scalePrVend,RoundingMode.HALF_UP);
                                                                            (custRiga.fakeObjPrVendita.Z_Num14Int4Dec__c!=null? custRiga.fakeObjPrVendita.Z_Num14Int4Dec__c.setScale(scalePrVend,RoundingMode.HALF_UP):0);
                                    
                                //if(rigaOff.Z_Sconto__c!=null)
                                    tmpRiga.Z_Sconto__c                     = //rigaOff.Z_Sconto__c.setScale(scaleSconto,RoundingMode.HALF_UP);
                                                                                (custRiga.fakeObjSconto.Z_Num3Int2Dec__c!=null?
                                                                                    custRiga.fakeObjSconto.Z_Num3Int2Dec__c.setScale(scaleSconto,RoundingMode.HALF_UP) :0);
                                //if(rigaOff.Z_Quantity__c!=null)
                                    tmpRiga.Z_Quantity__c                   = (rigaOff.Z_Quantity__c!=null?rigaOff.Z_Quantity__c.setScale(scaleQuantity,RoundingMode.HALF_UP):0);
                            
                            
                                //04/10/2016:ABorsani:aggiunto campo Z_QtaMinAcq__c
                                    tmpRiga.Z_QtaMinAcq__c = (rigaOff.Z_QtaMinAcq__c==null? 0: 
                                                                rigaOff.Z_QtaMinAcq__c.setScale(scaleQuantity,RoundingMode.HALF_UP)
                                                            );
                            
                                //system.debug('$$$ custRiga.missingTotPriceGG && !isVenditaDiretta '+ (custRiga.missingTotPriceGG && !isVenditaDiretta));
                                //Salvo il prezzo per il grossita solo in caso di vendita con grossista
                                //if(custRiga.missingTotPriceGG && !isVenditaDiretta)
                                //if(!isVenditaDiretta){    /*Dario Buitta 2023-09-08 Pulizia
                                    
                                    tmpRiga.Z_ListinoGG_Fisso__c = (custRiga.fakeObjListGGFisso.Z_Num14Int4Dec__c!=null? custRiga.fakeObjListGGFisso.Z_Num14Int4Dec__c:0);
                                    tmpRiga.Z_ListinoGG_Var__c = (custRiga.fakeObjListGGVar.Z_Num14Int4Dec__c!=null? custRiga.fakeObjListGGVar.Z_Num14Int4Dec__c:0);
                                    
                                    tmpRiga.Z_ScontoMedioGG__c  = rigaOff.Z_ScontoMedioGG__c;
                                    tmpRiga.Z_ScontoBase__c     = rigaOff.Z_ScontoBase__c; 
                                    tmpRiga.Z_MargineMedioGG__c = rigaOff.Z_MargineMedioGG__c;
                                //} /*Dario Buitta 2023-09-08 Pulizia
                                
                                tmpRiga.Z_Costo__c = (custRiga.fakeObjCostoFisso.Z_Num14Int4Dec__c!=null? custRiga.fakeObjCostoFisso.Z_Num14Int4Dec__c:0);
                            
                                //if(costoUdm_Accessible && fieldVisible.Z_CostoUdM__c && custRiga.prodFamEdit && isActiveLevelProd)                            
                                tmpRiga.Z_CostoUdM__c = (custRiga.fakeObjCostoVar.Z_Num14Int4Dec__c!=null? custRiga.fakeObjCostoVar.Z_Num14Int4Dec__c:0);
                                
                                //17/05/2016:ABorsani:salavtaggio costo PDB e PDB Group
                                //if(PDBAccess && fieldVisible.Z_TotaleCostoPDB__c && custRiga.prodFamEdit && isActiveLevelProd)                         
                                    tmpRiga.Z_Costo_PDB__c = (custRiga.fakeObjCostoPDB.Z_Num14Int4Dec__c!=null? custRiga.fakeObjCostoPDB.Z_Num14Int4Dec__c:0);
                                    
                                //if(PDBGrpAccess && fieldVisible.Z_TotaleCostoPDBGroup__c && custRiga.prodFamEdit && isActiveLevelProd)                           
                                    tmpRiga.Z_Costo_PDB_Group__c = (custRiga.fakeObjCostoPDBGroup.Z_Num14Int4Dec__c!=null? custRiga.fakeObjCostoPDBGroup.Z_Num14Int4Dec__c:0);
                                //
                                
                                if(descrTradotta_Accessible && fieldVisible.Z_DescrTradotta__c && isActiveLevelProd)
                                    tmpRiga.Z_DescrTradotta__c = rigaOff.Z_DescrTradotta__c;
                                
                                if(dimA_Accessible && fieldVisible.Z_DimA__c && isActiveLevelProd){
                                
                                    tmpRiga.Z_DimA__c = rigaOff.Z_DimA__c;
                                    
                                    if(tmpRiga.Z_DimA__c==null){
                                        tmpRiga.Z_DimA__c = 0;
                                        rigaOff.Z_DimA__c   = 0;    
                                    }
                                }
                                
                                if(dimB_Accessible && fieldVisible.Z_DimB__c && isActiveLevelProd){
                                    tmpRiga.Z_DimB__c = rigaOff.Z_DimB__c;
                                    
                                    if(tmpRiga.Z_DimB__c==null){
                                        tmpRiga.Z_DimB__c = 0;
                                        rigaOff.Z_DimB__c   = 0;
                                    }
                                }
                                
                                if(dimC_Accessible && fieldVisible.Z_DimC__c && isActiveLevelProd){
                                    tmpRiga.Z_DimC__c = rigaOff.Z_DimC__c;
                                    
                                    if(tmpRiga.Z_DimC__c==null){
                                        tmpRiga.Z_DimC__c = 0;
                                        rigaOff.Z_DimC__c   = 0;  
                                    }  
                                }
                                
                                if(dimU_Accessible && fieldVisible.Z_DimU__c && isActiveLevelProd){
                                    tmpRiga.Z_DimU__c = rigaOff.Z_DimU__c;
                                
                                    if(tmpRiga.Z_DimU__c==null){
                                        tmpRiga.Z_DimU__c = 0;
                                        rigaOff.Z_DimU__c   = 0;    
                                    }
                                }
                                
                                if(numFin_Accessible && fieldVisible.Z_NumFinestre__c && isActiveLevelProd){
                                    tmpRiga.Z_NumFinestre__c = rigaOff.Z_NumFinestre__c;
                                
                                    if(tmpRiga.Z_NumFinestre__c==null){
                                        tmpRiga.Z_NumFinestre__c    = '-';
                                        rigaOff.Z_NumFinestre__c    = '-';  
                                    }
                                }
                                
                                if(prVend_Accessible && fieldVisible.Z_Quantita__c){
                                    
                                    if(rigaOff.Z_Quantity__c==null)
                                        tmpRiga.Z_Quantity__c=0;
                                        
                                    if(rigaOff.Z_Quantity__c.scale()>scaleQuantity)
                                        tmpRiga.Z_Quantity__c = tmpRiga.Z_Quantity__c.setScale(scaleQuantity,RoundingMode.HALF_UP);
                                    
                                    tmpRiga.Z_Quantity__c = rigaOff.Z_Quantity__c;
                                }
                                
                                //27/01/2016:ABorsani:aggiunto metodo
                                initFieldsforSave(rigaOff, tmpRiga, fieldVisible);
                            
                                //system.debug('$$$ rigaOff.Z_ListinoGG_Fisso__c '+rigaOff.Z_ListinoGG_Fisso__c);
                                righeToUpdate.add(tmpRiga);
                        }
                    }
                }
                
                //****** Elaborazione prodotti commissioning ******
                //List<Z_ProdottoServizio__c> listProdServ = new List<Z_ProdottoServizio__c>();    //Dario Buitta 2023-08-03 Pulizia
                /*Z_ProdottoServizio__c tmpProdServ, newProdServ;
                
                Decimal value;          
                integer scaleImporto = Z_ProdottoServizio__c.Z_Importo__c.getDescribe().getScale(); 
                integer scaleAccPerc = Z_ProdottoServizio__c.Z_PercentualeAcconto__c.getDescribe().getScale();
                integer scaleSaldoPerc = Z_ProdottoServizio__c.Z_PercentualeSaldo__c.getDescribe().getScale();
                
                system.debug('$$$ listGrpComm.isEmpty() '+listGrpComm.isEmpty());
                for(CustGrpComm grpComm: listGrpComm)
                    for(RigaProdComm prodComm: grpComm.listProdComm){
                        
                        tmpProdServ = prodComm.prodServ;
                        system.debug('$$$ tmpProdServ '+tmpProdServ);
                        newProdServ             = new Z_ProdottoServizio__c(Id= tmpProdServ.Id);
                        
                        //Flag Attivo
                        newProdServ.Z_Attivo__c = !prodComm.selected;
                        
                        //Importo
                        value = tmpProdServ.Z_Importo__c;
                        if(value!=null && value.scale()> scaleImporto)
                            value = value.setScale(scaleImporto,RoundingMode.HALF_UP);
                        newProdServ.Z_Importo__c = value;
                        
                        //Percentuale acconto
                        value = tmpProdServ.Z_PercentualeAcconto__c;
                        if(value!=null && value.scale()> scaleAccPerc)
                                value = value.setScale(scaleAccPerc,RoundingMode.HALF_UP);
                        newProdServ.Z_PercentualeAcconto__c = value;
                        
                        //Percentuale saldo
                        value = tmpProdServ.Z_PercentualeSaldo__c;
                        if(value!=null && value.scale()> scaleSaldoPerc)
                            value = value.setScale(scaleSaldoPerc,RoundingMode.HALF_UP);
                        
                        newProdServ.Z_PercentualeSaldo__c = value;
                        
                        listProdServ.add(newProdServ);                              
                    } //for(RigaProdComm prodComm: grpComm.listProdComm)
                */
                
                //Util_OffertaManageCalcoli.elaboraCommissioning(listProdServ, listGrpComm);    //Dario Buitta 2023-08-03 Pulizia
                
                sp = Database.setSavepoint();

                /*Dario Buitta 2023-08-03 Pulizia
                //Aggiorno i prodotto di commissioning
                if(!listProdServ.isEmpty())
                    update listProdServ;*/
                
                //Aggiorno l'offerta
                if(!tmpOff.isEmpty())
                    update tmpOff;
                
                //Aggiorno i gruppi
                if(!listGrp.isEmpty())
                    update listGrp;
                
                if(!righeToUpdate.isEmpty()){
                    //system.debug('$$$ righeToUpdate[1]'+righeToUpdate[1]);
                    upsert righeToUpdate;
                
                    loadOffertaGrpRighe();  
                }
            }
        }catch(Exception e){
            
            if(sp!=null)
                Database.rollback(sp);
                
            SystemMessage.messageError(SystemMessage.getWellFormedMessage(e));
        }
        
        //pagina = new PageReference('/apex/Offerta_ManagePrice?idOfferta='+offerta.off.Id);
        return pagina;
    }
    
    //27/01/2016:ABorsani: aggiunto metodo
    void initFieldsforSave(Z_RigaOfferta__c rigaOffOrig, Z_RigaOfferta__c rigaUpd, Z_VisibilitaCampiPrevSistema__c fieldVisible){
        
        if(fieldVisible.Z_NonFornibile__c && NonFornEditable)
            rigaUpd.Z_NonFornibile__c = rigaOffOrig.Z_NonFornibile__c;
        
    }
    
    static boolean NonFornEditable{
        
        get{ if(NonFornEditable==null)
                NonFornEditable = Z_RigaOfferta__c.Z_NonFornibile__c.getDescribe().isUpdateable();
                
             return NonFornEditable;
        }
        set;
    }
    
    void loadOffertaGrpRighe(){
        
        /*String queryOff = getAllfieldsQuery('Z_Offerta__c',false);
        queryOff += ',Z_Listino__r.Z_Validita_Listino__c, Z_Listino__r.Name, Z_Richiesta_Preventivo__r.Z_VenditaDiretta__c '+
                ' from '+SObjectType.Z_Offerta__c.getName();
                        
        queryOff += ' where id=\''+idOfferta+'\'';
        system.debug('### queryOff: '+queryOff);
        
        List<Z_Offerta__c> voff = Database.query(queryOff);
        */
        
        //24/10/2013:ABorsani: aggiunto campo Z_MargMedGGFTC__c
        //13/05/2016:ABorsani:aggiunto campo Z_ScontoGG__c
        //29/07/2017:ABorsani: aggiunto campi Z_TotCostoTrasf__c, Z_TotNettoIQ__c, Z_TotaleNetto_GG__c
        List<Z_Offerta__c> voff = [select id, Name, Z_Tipo__c, Z_Margine__c,Z_Sconto__c, 
                                            Z_TotaleVendita__c, Z_TotaleListino__c,
                                            Z_MargineMedioGG__c, Z_Costo__c,
                                            /*Dario Buitta 2023-09-11 Pulizia Z_TotCommissioning__c,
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
                                            Z_MargMedGGFTC__c,
                                            Z_ScontoGG__c, Z_PrezzoTrasformazione__c, Z_TotCostoTrasf__c, Z_TotNettoIQ__c, 
                                            Z_TotaleNetto_GG__c
                                            /*
                                            //15/10/2014:ABorsani: aggiunto altri campi
                                            Z_ChiamataOspedaliera__c, Z_GasMedicali__c, Z_NumAreeComuni__c, Z_NumLettiTestaletto__c,
                                            Z_PMS__c, Z_Termoregolazione__c, Z_TipologiaStruttura__c, Z_TipoTerziario__c, Z_TipoTestaletto__c
                                            //10/02/2015:ABorsani:aggiunto campi
                                            ,Z_TermRegPicklist__c
                                            */
                                   from Z_Offerta__c
                                   where id= :idOfferta];
        
        String fieldSetName;
        
        if(!vOff.isEmpty()){
            //offerta = vOff[0];            
            Offerta__c offCS = Offerta__c.getInstance(); 
            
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
            
            // 14/10/2015 -RB: aggiunti campi Z_TotaleCostoPDB__c e Z_TotaleCostoPDBGroup__c
            //27/01/2016:ABorsani: aggiunto campo Z_NonFornibile__c
            //13/05/2016:ABorsani:aggiunto campo Z_ArtScontoGG__c
            //31/05/2016:ABorsani:aggiunto campo Z_TotalePrezzoGG__c 
            //13/09/2016:ABorsani:aggiunto campo Z_QtaMinAcq__c 
            List<Z_VisibilitaCampiPrevSistema__c> listVisibilita = 
                [Select Z_Sistema__c, Z_Sconto__c, Z_Quantita__c, Z_PrezzoVendita__c, Z_PrezzoUnitarioVariabile__c, 
                    Z_PrezzoListino__c, Z_PrezzoListinoFisso__c, Z_Posizione__c, Z_NoteDim__c, Z_Margine__c, 
                    Z_MargineModifica__c, Z_LivelloGrpPrevSist__c, Z_DimU__c, Z_DimC__c, Z_DimB__c, Z_DimA__c, 
                    Z_Descrizione__c, Z_DescrTradotta__c, Z_CostoFisso__c, Z_CostoUdM__c, Z_CostoUnitarioTotale__c,
                    Z_TotaleCosto__c, Z_CodProd__c, Z_PrezzoGGFisso__c , Z_PrezzoGGVar__c, Z_PrezzoGGFinale__c,
                    Z_NumFinestre__c, Z_NoteFinestre__c, Z_TotaleCostoPDB__c, Z_TotaleCostoPDBGroup__c, Z_NonFornibile__c,
                    Z_ArtScontoGG__c, Z_TotalePrezzoGG__c, Z_QtaMinAcq__c
                From Z_VisibilitaCampiPrevSistema__c
                where Z_Sistema__c INCLUDES(:offerta.off.Z_Tipo__c)];
            
            system.debug('$$$ listVisibilita '+listVisibilita);
            
            if(!listVisibilita.isEmpty())
                fieldVisible = listVisibilita[0];
                
            margineOff =  offerta.off.Z_Margine__c; 
        }       
        
        /*
        String queryGruppoOff = getAllfieldsQuery('Z_Gruppo_offerta__c',false);
        String queryProd = getAllfieldsQuery('Z_RigaOfferta__c',false);
        //26/07/2012:ABorsani: recupero i campi relativi al prodotto
        queryProd += ', Z_Prodotto__r.Family, Z_Prodotto__r.Name, Z_Prodotto__r.Z_Dimensione__c ';
        queryProd += ' from Righe_offerta__r  order by Z_Posizione__c NULLS LAST ';
        queryGruppoOff +=', ('+queryProd+') from Z_Gruppo_offerta__c';
        //queryGruppoOff += ' where Z_Offerta__c=\''+offerta.Id+'\'';
        queryGruppoOff += ' where Z_Offerta__c=\''+offerta.off.Id+'\'';
        system.debug('### queryGruppoOff: '+queryGruppoOff);
        //gruppi = Database.query(queryGruppoOff);
        */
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
        integer grpIndex = 0;
        
        //24/10/2013:ABorsani: aggiunto campo Z_Offerta__r._Z_MargMedGGFTC__c
        //10/12/2013:ABorsani: aggiunto campi Z_TotQMC_ListinoStandard__c e Z_TotQMC_ListinoGG__c
        //07/01/2014:ABorsani: aggiunto campo Z_Descrizione_Articolo_Speciale__c
        // 14/10/2015 -RB: aggiunti campi Z_TotalCostoPDB__c, Z_TotaleCostoPDBGroup__c, Z_Costo_PDB__c, Z_Costo_PDB_Group__c
        //27/01/2016:ABorsani: aggiunto campo Z_NonFornibile__c
        //13/05/2016:ABorsani: aggiunto campo Z_ScontoGGForm__c, Z_ScontoGG__c
        //31/05/2016:ABorsani: aggiunto campo Z_TotalePrezzoGG__c sulle righe
        //13/09/2016:ABorsani: aggiunto campo Z_Prodotto__r.Z_Quantit_Confezione__c
        //04/10/2016:ABorsani: aggiunto campo Z_QtaMinAcq__c e rimosso Z_Prodotto__r.Z_Quantit_Confezione__c
        //16/02/2017:ABorsani: aggiunto campo Z_QDR__c, Z_TotNettoIQ__c, Z_MargineMedioGG2__c, Z_TotaleCostoNONBT__c, Z_CostoTrasf__c, Z_PrezzoNUIQ__c, Z_PrezzoTrasf__c
        //29/07/2017:ABorsani: aggiunto campo Z_TotCostoTrasf__c
        List<Z_Gruppo_offerta__c> tmplistGrpOff = [SELECT Id, Name, Z_QuadroMontatoCablato__c, CurrencyIsoCode, Z_Quantita__c, Z_Tempo_Montaggio__c, Z_TotaleListinoNOQMC__c, Z_TotaleListinoGG__c,
                                                        Z_MargineMedioGG__c, Z_TotaleCosto__c, Z_TotaleVendita__c,Z_Sconto__c, Z_PrezzoTrasfIQ__c, Z_TotCostoTrasf__c,
                                                        Z_Margine__c,Z_TotaleListino__c, Z_CostoMontaggioQMC__c,Z_TotaleCostoPRI__c,
                                                        Z_Fornitore__c, Z_RicaricaQDR__c, // MRigamonti 26-03-19 added Fornitore and RicaricaQDR
                                                        Z_Totale_costo_NON_BT_rivalutato__c, Z_TotaleGG__c,Z_Indicizzazione__c,Z_Note_Validita__c,
                                                        Z_Offerta__r.Z_MargMedGGFTC__c, Z_TotQMC_ListinoStandard__c, Z_TotQMC_ListinoGG__c,Z_Descrizione_Articolo_Speciale__c,
                                                        Z_OreMDOExtra__c, Z_ValoreACQExtra__c, Z_Descrizione__c,Z_ScontoGG__c, Z_TotalePrezzoGG__c ,
                                                        Z_TotaleCostoPDB__c, Z_TotaleCostoPDBGroup__c, Z_CostoMatConsumo__c, Z_CostoTrasporto__c, Z_MaxCostoManodoperaSTC__c ,
                                                        Z_TotNettoIQ__c, Z_QDR__c, Z_MargineMedioGG2__c, Z_TotaleCostoNONBT__c, Z_CostoTrasf__c, Z_PrezzoNUIQ__c, Z_PrezzoTrasf__c,
                                                        (SELECT Id, Z_PrezzoListinoFisso__c,Z_ListinoGG_Fisso__c,Z_ListinoGG_Var__c,Z_PrezzoGG__c,
                                                                Z_PrezzoUnitarioVariabile__c, Z_PrezzoListino__c,Z_Sconto__c, Z_PrezzoVendita__c, Z_TotaleVendita__c,
                                                                Z_Costo__c,Z_CostoUdM__c,Z_CostoUnitarioTotale__c,Z_CostoMontaggio__c,Z_Margine__c, Z_QMC_ScontoBT1__c,Z_QMC_ScontoBT2__c,
                                                                Z_QMC_ScontoBT3__c, Z_QMC_AumentoBT1__c, Z_QMC_AumentoBT2__c,Z_QMC_ScontoLG1__c,Z_QMC_ScontoLG2__c,
                                                                Z_QMC_ScontoLG3__c,Z_QMC_AumentoLG1__c,Z_QMC_AumentoLG2__c, Z_QMC_AumentoMontaggio1__c, 
                                                                Z_QMC_AumentoMontaggio2__c, Z_CostoMontaggioSTC__c, Z_QMC_AumentoNONBT1__c, Z_QMC_AumentoNONBT2__c,
                                                                Z_ListinoGG__c, Z_QMC__c, Z_NON_BT_LG__c, Z_MargineMedioGG__c, Z_Quantity__c, Z_DescrTradotta__c, Z_DimA__c,
                                                                Z_DimB__c, Z_DimC__c, Z_DimU__c, Z_NumFinestre__c,Z_ScontoMedioGG__c,Z_ScontoBase__c,
                                                                Z_CostoManodoperaSTC__c, Z_Posizione__c,Z_Prodotto__c,Z_CodiceProdotto__c,Z_Marchio__c,
                                                                Z_Prodotto__r.Family, Z_Prodotto__r.Name, Z_Prodotto__r.Z_Dimensione__c, Z_Descrizione__c,
                                                                Z_NoteFinestre__c, Z_NoPrezzoListino__c,Z_NoPrezzoListinoGG__c, Z_AumentoCostoNONBT__c, Z_NonFornibile__c, 
                                                                Z_Costo_PDB__c, Z_Costo_PDB_Group__c, Z_ScontoGGForm__c,  Z_TotalePrezzoGG__c, Z_QtaMinAcq__c
                                                        FROM Righe_Offerta__r
                                                        ORDER BY Z_Posizione__c, Name NULLS LAST) 
                                                   FROM  Z_Gruppo_offerta__c
                                                   WHERE Z_Offerta__c = :offerta.off.Id
                                                   ORDER BY Name];
        
        for(Z_Gruppo_offerta__c grpOff: tmplistGrpOff){ //Database.query(queryGruppoOff)){
            gruppi.add(new CustGrpOff(grpOff, setProdFamiliesEditable, fsGrp));
            
            if(gruppi[grpIndex].missingCost && !offerta.missingCost){
                offerta.missingCost = true;
                offerta.regeneratePickListProp();
            }
            grpIndex++;
        }


        //Verifico la presenza del commissioning
        /*Dario Buitta 2023-08-03 Pulizia
        
        List<Z_ProdottoServizio__c> listProdServ = [select id, Name, Z_Descrizione__c, Z_Importo__c,Z_PercentualeAcconto__c,
                                                            Z_Acconto__c, Z_PercentualeSaldo__c,Z_Saldo__c,Z_Attivo__c 
                                                    from Z_ProdottoServizio__c
                                                    where Z_Offerta__c= :idOfferta];

        
        //
        //String queryProdServ = getAllfieldsQuery(Z_ProdottoServizio__c.sObjectType.getDescribe().getName(),true);
        //queryProdServ += ' Where Z_Offerta__c= :idOfferta';
        //
        
        //
        //List<Z_ProdottoServizio__c> listProdServ = 
        //                      [Select  Z_Saldo__c,  Z_ProdottoSaldo__c,  Z_ProdottoAcconto__c,  Z_PercentualeSaldo__c,  
        //                              Z_PercentualeAcconto__c,  Z_Offerta__c,  Z_Importo__c,  Z_FatturazioneSaldo__c,  
        //                              Z_FatturazioneAcconto__c,  Z_Descrizione__c,  Z_Acconto__c,Z_Attivo__c 
        //                       From Z_ProdottoServizio__c
        //                       Where Z_Offerta__c= :idOfferta];
        //
        
        //List<Z_ProdottoServizio__c> listProdServ = Database.query(queryProdServ);
        
        listGrpComm = new List<Util_OffertaManageCalcoli.CustGrpComm>();
                         
        if(!listProdServ.isEmpty()){    //Aggiungo gruppo commissioning
            
            Z_Gruppo_offerta__c grpComm = new Z_Gruppo_offerta__c(Name='Commissioning');
            
            //Creo la lista che avrà un solo gruppo legato al commissioning 
            listGrpComm.add(new Util_OffertaManageCalcoli.CustGrpComm(grpComm, listProdServ));
            
        } //if(!listProdServ.isEmpty())     */

        manageMargine = true;
        
        if(gruppi.isEmpty())
            manageMargine = false;
        else{
        
            boolean found = false;
            
            /*
            //Verifico la presenza del costo su tutti i prodotti per consentire la modifica del margine
            //for(Z_Gruppo_offerta__c grpOff: gruppi){
            for(CustGrpOff custGrpOff: gruppi){
                for(CustRigaOff custRigaOff: custGrpOff.listRigaOff)
                    if(custRigaOff.rigaOff.Z_Costo__c==null){
                        
                        found = true;
                        manageMargine = false;
                    }
                
                if(found)
                    break;
            } //for(Z_Gruppo_offerta__c grpOff: gruppi)
            */
            
            /*
            //27/08/2012:ABorsani: imposto la descrizione se non definita
            //for(Z_Gruppo_offerta__c grpOff: gruppi){
            for(Z_Gruppo_offerta__c grpOff: listGrpOff.grpOff){
                
                mapGrpMargine.put(grpOff.Id, grpOff.Z_Margine__c==null?0:grpOff.Z_Margine__c);
                
                for(Z_RigaOfferta__c rigaOff: grpOff.Righe_offerta__r){
                    
                    mapRigaOffMargine.put(rigaOff.Id, rigaOff.Z_Margine__c);
                    
                    if(rigaOff.Z_Descrizione__c==null)
                        rigaOff.Z_Descrizione__c = rigaOff.Z_Prodotto__r.Name;
                }
                        
            }*/
            
        } //if(gruppi.isEmpty())
        
    }
    
   //Restituisce il gruppo su cui si deve applicare un calcolo
    CustGrpOff detectCurrentGroup(){
        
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
    
    public void EnableSection(){
        
        isActiveLevelProd   = (selectedVal==''+Choice.Prodotto);
        isActiveLevelGruppo = (selectedVal==''+Choice.Gruppo);
        isActiveLevelOfferta= (selectedVal==''+Choice.Offerta);
        
        //Ricarico l'offerta
        loadOffertaGrpRighe();
        
        system.debug('$$$ isActiveLevelGruppo '+isActiveLevelGruppo);
    }
    
    /*
    //Funzione che ritorna una query con tutti i campi di un oggetto
    //se fromClouse è true viene aggiunta anche la where statement
    String getAllfieldsQuery(String sobj,boolean fromClouse){
        
        String retVal;
        Schema.Sobjecttype sot = Schema.getGlobalDescribe().get(sobj);
        
        if(sot!=null){
            
            String query = 'Select ';
            for(Schema.SObjectField campo: sot.getDescribe().fields.getMap().values())
                query += campo.getDescribe().getName()+',';
            
            query=query.substring(0,query.length()-1);
            if(fromClouse)
                query += ' from '+sobj+'';
            
            retVal = query;
        }
        
        return retVal;
    }
    */
    //*************  CLASSI CUSTOM ***********************
    
    public class CustOff{
        
        public Z_Offerta__c off                     {get; set;}
        
        public Decimal      margine                 {get; set;}
        public Decimal      margineHid              {get; set;}
        
        public Decimal      sconto                  {get; set;}
        public Decimal      scontoHid               {get; set;}
        
        public Decimal      totVend                 {get; set;}
        public Decimal      totVendHid              {get; set;}
        
        public Z_FakeObject__c  fakeObjTotList      {get; set;}
        public Z_FakeObject__c  fakeObjTotVend      {get; set;}
        public Z_FakeObject__c  fakeObjMargine      {get; set;}
        public Z_FakeObject__c  fakeObjSconto       {get; set;}
        
        public List<Schema.FieldSetMember> listFields   {get; set;}
        
        public String selProp                       {get; set;}
        public List<SelectOption>   listProp        {get; set;}
             
        public boolean      missingCost             {get; set;}
         
        public CustOff(Z_Offerta__c off, Schema.FieldSet fs){
        
            missingCost = false;
            
            this.off    = off;  
            margine     = off.Z_Margine__c;
            sconto      = off.Z_Sconto__c;
            totVend     = off.Z_TotaleVendita__c;
            //totListHid    = off.Z_TotaleListino__c; 
            //costoHid  = off.Z_Costo__c;

            totVendHid  = totVend;
            scontoHid   = sconto;
            margineHid  = margine;

            fakeObjTotList  = new Z_FakeObject__c(Z_Num14Int4Dec__c = off.Z_TotaleListino__c);
            fakeObjTotVend  = new Z_FakeObject__c(Z_Num14Int4Dec__c = off.Z_TotaleVendita__c);
            fakeObjSconto   = new Z_FakeObject__c(Z_Num3Int2Dec__c  = off.Z_Sconto__c);
            fakeObjMargine  = new Z_FakeObject__c(Z_Num3Int2Dec__c  = off.Z_Margine__c);    
                 
            listProp = new List<SelectOption>();
            for(Propagazione prop: Propagazione.values())
                //17/10/2013:ABorsani: rimosso controllo mancanza costo
                //listprop.add(new SelectOption(prop.Name(), prop.Name(), (prop==Propagazione.Margine && missingCost)));
                listprop.add(new SelectOption(prop.Name(), prop.Name()));
            
            if(fs!=null)
                listFields = fs.getFields();
        }
        
        public void regeneratePickListProp(){
            
            listProp.clear();
            for(Propagazione prop: Propagazione.values())
                //17/10/2013:ABorsani: non si gestisce la mancanza del costo
                //listprop.add(new SelectOption(prop.Name(), prop.Name(), (prop==Propagazione.Margine && missingCost)));
                listprop.add(new SelectOption(prop.Name(), prop.Name()));
            
        }
    }
    
    public class CustGrpOff{
        
        public Z_Gruppo_offerta__c  grpOff          {get; set;}
        
        public Decimal              margine         {get; set;}
        public Decimal              margineHid      {get; set;}
        
        public Decimal              sconto          {get; set;}
        public Decimal              scontoHid       {get; set;}
        
        public Z_FakeObject__c  fakeObjTotList      {get; set;}
        public Z_FakeObject__c  fakeObjTotVend      {get; set;}
        public Z_FakeObject__c  fakeObjMargine      {get; set;}
        public Z_FakeObject__c  fakeObjSconto       {get; set;}
        public Z_FakeObject__c  fakeObjCostoManQMC  {get; set;}
        public Z_FakeObject__c  fakeObjMargGG       {get; set;}
        
        public Z_FakeObject__c  fakeObjScontoGG     {get; set;}
        
        //public Decimal                totList     {get; set;}
        //public Decimal                totListHid  {get; set{totList = totListHid = value;}}
        
        public Decimal              totVend     {get; set;}
        public Decimal              totVendHid  {get; set;}
        
        //public Decimal                costoHid    {get; set;}
        
        public List<CustRigaOff>    listRigaOff {get; set;}
        
        public List<Schema.FieldSetMember>  fsGrpFields {get; set;}
        
        public String selProp                   {get; set;}
        public List<SelectOption>   listProp    {get; set;}
        
        public boolean      missingCost     {get; set;}
        
        public CustGrpOff(Z_Gruppo_offerta__c grpOff, Set<String> setProdFamiliesEditable, Schema.FieldSet fsGrp){
            
            missingCost = false;
            
            this.grpOff     = grpOff;
            //margine           = grpOff.Z_Margine__c;
            //sconto            = grpOff.Z_Sconto__c;
            //totVend           = grpOff.Z_TotaleVendita__c;
            
            listRigaOff = new List<CustRigaOff>();
            integer rowIndex = 0;
            for(Z_RigaOfferta__c rigaOff: grpOff.Righe_Offerta__r){
                listRigaOff.add(new CustRigaOff(rigaOff,
                                        setProdFamiliesEditable.contains(rigaOff.Z_Prodotto__r.Family),
                                        grpOff.Z_QuadroMontatoCablato__c));
                                        
                if(listRigaOff[rowIndex].missingCost)
                    missingCost = true;
                    
                rowIndex++;
            }
            
            totVend     = grpOff.Z_TotaleVendita__c;
            sconto      = grpOff.Z_Sconto__c;
            margine     = grpOff.Z_Margine__c;
            
            fakeObjTotList  = new Z_FakeObject__c(Z_Num14Int4Dec__c =grpOff.Z_TotaleListino__c);
            fakeObjTotVend  = new Z_FakeObject__c(Z_Num14Int4Dec__c =grpOff.Z_TotaleVendita__c);
            fakeObjSconto   = new Z_FakeObject__c(Z_Num3Int2Dec__c  =grpOff.Z_Sconto__c);
            fakeObjMargine  = new Z_FakeObject__c(Z_Num3Int2Dec__c  =grpOff.Z_Margine__c);
            //24/10/2013:ABorsani: valore popolato di da campo su offerta
            fakeObjMargGG   = new Z_FakeObject__c(Z_Num3Int2Dec__c  =grpOff.Z_Offerta__r.Z_MargMedGGFTC__c);
            fakeObjScontoGG = new Z_FakeObject__c();
                        
            Decimal costoManodoperaSTC = !grpOff.Righe_Offerta__r.isEmpty() && 
                                         grpOff.Righe_Offerta__r[0].Z_CostoManodoperaSTC__c!=null? grpOff.Righe_Offerta__r[0].Z_CostoManodoperaSTC__c : 0;
         
            fakeObjCostoManQMC = new Z_FakeObject__c(Z_Num14Int4Dec__c= costoManodoperaSTC);
            
            totVendHid  = totVend;
            scontoHid   = sconto;
            margineHid  = margine;
            
            //costoHid      = grpOff.Z_Costo__c;
            //totListHid        = grpOff.Z_TotaleListino__c;
            if(fsGrp!=null)
                fsGrpFields = fsGrp.getFields();
                
            listProp = new List<SelectOption>();
            for(Propagazione prop: Propagazione.values())
                //17/10/2013:ABorsani: non si gestisce la mancanza del costo
                //listprop.add(new SelectOption(prop.Name(),prop.Name(), (prop==Propagazione.Margine && missingCost)));
                listprop.add(new SelectOption(prop.Name(),prop.Name()));
        }
    }
    
    /*
    //Rappresenta il gruppo di commissioning
    public class CustGrpComm{
        
        public Z_Gruppo_offerta__c  grpOff          {get; set;}
        public List<RigaProdComm>   listProdComm    {get; set;}
        
        public CustGrpComm(Z_Gruppo_offerta__c grpOff, List<Z_ProdottoServizio__c> listProdServ){
            
            this.grpOff         = grpOff;
            
            //Creo la lista dei prodotti in commissioning
            listProdComm = new List<RigaProdComm>();
            system.debug('$$$ listProdServ '+listProdServ);
            for(Z_ProdottoServizio__c prodServ: listProdServ)
                listProdComm.add(new RigaProdComm(prodServ));
        }
        
    }
    
    public class RigaProdComm{
        
        public boolean selected                 {get; set;}
        public Z_ProdottoServizio__c prodServ   {get; set;}
        
        public RigaProdComm(Z_ProdottoServizio__c prodServ){
            
            this.prodServ = prodServ;
            selected = !prodServ.Z_Attivo__c;
        }
        
    }
    */
    
    public class CustRigaOff{
        
        public Z_RigaOfferta__c rigaOff                 {get; set;}
        public Decimal          margine                 {get; set;}
        public Decimal          sconto                  {get; set;}
        
        public Z_FakeObject__c  fakeObjListFisso        {get; set;}
        public Z_FakeObject__c  fakeObjListGGFisso      {get; set;}
        public Z_FakeObject__c  fakeObjListGGVar        {get; set;}
        public Z_FakeObject__c  fakeObjPrezzoGGFinale   {get; set;}
        public Z_FakeObject__c  fakeObjListVar          {get; set;}
        public Z_FakeObject__c  fakeObjTotList          {get; set;}
        public Z_FakeObject__c  fakeObjSconto           {get; set;}
        public Z_FakeObject__c  fakeObjPrVendita        {get; set;}
        public Z_FakeObject__c  fakeObjTotVend          {get; set;}
        public Z_FakeObject__c  fakeObjCostoFisso       {get; set;}
        public Z_FakeObject__c  fakeObjCostoVar         {get; set;}
        public Z_FakeObject__c  fakeObjTotCosto         {get; set;}
        // 14/10/2015 -RB: aggiunte variabili
        public Z_FakeObject__c  fakeObjCostoPDB         {get; set;}
        public Z_FakeObject__c  fakeObjCostoPDBGroup    {get; set;}
        // -RB: end
        public Z_FakeObject__c  fakeObjMargine          {get; set;}
        //public Z_FakeObject__c    fakeObjListFisso    {get; set;}

        public Decimal          totVend     {get; set;}
        public Decimal          totVendHid  {get; set;}

        //Indica se la famiglia del prodotto risulta fra quelle modificabili
        public boolean          prodFamEdit {get; set;}
        
       /* //28/01/2013:ABorsani: create variabili per calcoli automatici
        public Decimal totScontiBT  {get; set;}
        public Decimal totMont      {get; set;}
        public Decimal totScontiLG  {get; set;}
        public Decimal totAumNonBT  {get; set;}
        */
        
        public Decimal totScontoMarchio {get; set;}
        public Decimal totMontaggio     {get; set;}
        public Decimal totNonBT         {get; set;}
        
        //public boolean readOnlyRow    {get; set;}
        public boolean missingListPrice {get; set;}
        public boolean missingCost      {get; set;}
        
        public boolean missingTotPriceGG    {get; set;}
        
        public Z_FakeObject__c fakeObjCostoMontaggio    {get; private set;}
        
        public String isQMC         {get; set;}
        public String isNONBTLG     {get; set;}
        
        public decimal aumCostBT    {get; set;}
        public decimal costMontSTC  {get; set;}
        public decimal costUnitTot  {get; set;}
        
        public CustRigaOff(Z_RigaOfferta__c rigaOff, boolean prodFamEdit, boolean isGruppoQMC){
            
            this.rigaOff                = rigaOff;
            
            costMontSTC     = rigaOff.Z_CostoMontaggioSTC__c;
            aumCostBT       = rigaOff.Z_AumentoCostoNONBT__c;
            costUnitTot     = rigaOff.Z_CostoUnitarioTotale__c;
            
            fakeObjListFisso            = new Z_FakeObject__c(Z_Num14Int4Dec__c=rigaOff.Z_PrezzoListinoFisso__c);
            fakeObjListGGFisso          = new Z_FakeObject__c(Z_Num14Int4Dec__c=rigaOff.Z_ListinoGG_Fisso__c);
            fakeObjListGGVar            = new Z_FakeObject__c(Z_Num14Int4Dec__c=rigaOff.Z_ListinoGG_Var__c);
            fakeObjPrezzoGGFinale       = new Z_FakeObject__c(Z_Num14Int4Dec__c=rigaOff.Z_PrezzoGG__c);
            fakeObjListVar              = new Z_FakeObject__c(Z_Num14Int4Dec__c=rigaOff.Z_PrezzoUnitarioVariabile__c);
            fakeObjTotList              = new Z_FakeObject__c(Z_Num14Int4Dec__c=rigaOff.Z_PrezzoListino__c);
            fakeObjSconto               = new Z_FakeObject__c(Z_Num3Int2Dec__c=rigaOff.Z_Sconto__c);
            fakeObjPrVendita            = new Z_FakeObject__c(Z_Num14Int4Dec__c=rigaOff.Z_PrezzoVendita__c);
            fakeObjTotVend              = new Z_FakeObject__c(Z_Num14Int4Dec__c=rigaOff.Z_TotaleVendita__c);
            fakeObjCostoFisso           = new Z_FakeObject__c(Z_Num14Int4Dec__c=rigaOff.Z_Costo__c);
            fakeObjCostoVar             = new Z_FakeObject__c(Z_Num14Int4Dec__c=rigaOff.Z_CostoUdM__c);
            fakeObjTotCosto             = new Z_FakeObject__c(Z_Num14Int4Dec__c=rigaOff.Z_CostoUnitarioTotale__c);
            // 14/10/2015 -RB: inizializzate variabili aggiuntive
            fakeObjCostoPDB             = new Z_FakeObject__c(Z_Num14Int4Dec__c=rigaOff.Z_Costo_PDB__c);
            fakeObjCostoPDBGroup        = new Z_FakeObject__c(Z_Num14Int4Dec__c=rigaOff.Z_Costo_PDB_Group__c);
            // -RB: end
            
            fakeObjCostoMontaggio       = new Z_FakeObject__c(Z_Num14Int4Dec__c= (isGruppoQMC? rigaOff.Z_CostoMontaggio__c : 0));
            fakeObjMargine              = new Z_FakeObject__c(Z_Num3Int2Dec__c=rigaOff.Z_Margine__c);
            
            margine                     = rigaOff.Z_Margine__c;
            //fakeObj.Z_Perc3Int2Dec__c     = rigaOff.Z_Margine__c;
            
            this.prodFamEdit            = prodFamEdit; 
            
            if(rigaOff.Z_Descrizione__c==null)
                rigaOff.Z_Descrizione__c = rigaOff.Z_Prodotto__r.Name;
            
            totVend                     = rigaOff.Z_TotaleVendita__c;
           // fakeObj.Z_Num14Int4Dec__c     = totVend;
            
            totVendHid  = totVend;
            
            
            if(rigaOff.Z_Marchio__c=='BT')
                totScontoMarchio =  (1-(rigaOff.Z_QMC_ScontoBT1__c!=null?rigaOff.Z_QMC_ScontoBT1__c/100 : 0)) *
                                    (1-(rigaOff.Z_QMC_ScontoBT2__c!=null?rigaOff.Z_QMC_ScontoBT2__c/100 : 0)) *
                                    (1-(rigaOff.Z_QMC_ScontoBT3__c!=null?rigaOff.Z_QMC_ScontoBT3__c/100 : 0)) *
                                    (1-(rigaOff.Z_QMC_AumentoBT1__c!=null?rigaOff.Z_QMC_AumentoBT1__c/100 : 0)) *
                                    (1-(rigaOff.Z_QMC_AumentoBT2__c!=null?rigaOff.Z_QMC_AumentoBT2__c/100 : 0)) ;
            else
                if(rigaOff.Z_Marchio__c=='LG')
                    totScontoMarchio =  (1-(rigaOff.Z_QMC_ScontoLG1__c!=null?rigaOff.Z_QMC_ScontoLG1__c/100 : 0)) *
                                        (1-(rigaOff.Z_QMC_ScontoLG2__c!=null?rigaOff.Z_QMC_ScontoLG2__c/100 : 0)) *
                                        (1-(rigaOff.Z_QMC_ScontoLG3__c!=null?rigaOff.Z_QMC_ScontoLG3__c/100 : 0)) *
                                        (1+(rigaOff.Z_QMC_AumentoLG1__c!=null?rigaOff.Z_QMC_AumentoLG1__c/100 : 0)) *
                                        (1+(rigaOff.Z_QMC_AumentoLG2__c!=null?rigaOff.Z_QMC_AumentoLG2__c/100 : 0)) ;
                else
                    totScontoMarchio = 0;
            
            totMontaggio = (1+(rigaOff.Z_QMC_AumentoMontaggio1__c!=null?(rigaOff.Z_QMC_AumentoMontaggio1__c/100) : 0)) *
                            (1+(rigaOff.Z_QMC_AumentoMontaggio2__c!=null?rigaOff.Z_QMC_AumentoMontaggio2__c/100 : 0)) *
                            (rigaOff.Z_CostoMontaggioSTC__c!=null?rigaOff.Z_CostoMontaggioSTC__c:0);
                            
            totNonBT = (1+(rigaOff.Z_QMC_AumentoNONBT1__c!=null?rigaOff.Z_QMC_AumentoNONBT1__c/100 : 0)) *
                       (1+(rigaOff.Z_QMC_AumentoNONBT2__c!=null?rigaOff.Z_QMC_AumentoNONBT2__c/100 : 0));
                                    
            //readOnlyRow   = (rigaOff.Z_PrezzoListino__c==null || rigaOff.Z_PrezzoListino__c<=0) || 
            //            (rigaOff.Z_CostoUnitarioTotale__c==null || rigaOff.Z_CostoUnitarioTotale__c<=0);
                
            missingListPrice    =  (rigaOff.Z_PrezzoListino__c==null || rigaOff.Z_PrezzoListino__c<=0);
            missingCost         =  (rigaOff.Z_CostoUnitarioTotale__c==null || rigaOff.Z_CostoUnitarioTotale__c<=0);             
              
            missingTotPriceGG = (rigaOff.Z_ListinoGG__c==null || rigaOff.Z_ListinoGG__c<=0);
            
            isQMC       = rigaOff.Z_QMC__c;
            isNONBTLG   = rigaOff.Z_NON_BT_LG__c;
        }
    }
    
}