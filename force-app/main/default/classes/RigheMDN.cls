/**
*   Autore:         Santi Anastasi
*   Data creazione: 27/05/2015
*   Descrizione:    Contiene i metodi richiamati dal trigger omonimo sull'oggetto Z_Righe_MDN__c
*   Test Classes:   Test_RigheMDN, Metodi_Test_MDN, Test_SelezioneProduct2,
*                   Test_RicalcolaDatoEconomiciController, TEST_BS_GenereTrattativa
*
**/
public class RigheMDN { 

    static final String CLASS_NAME = RigheMDN.class.getName();
    
    public static void valorizzaCampiPromo(List<Z_Righe_MDN__c> listNew, Map<Id,Z_Righe_MDN__c> mapOld) {
        List<Z_Righe_MDN__c> righeWithPromoList = new List<Z_Righe_MDN__c>();
        Set<Id> promoId = new Set<Id>();

        for(Z_Righe_MDN__c riga : listNew){
            if(riga.Promozione__c!=null && (riga.Id==null || (riga.Id!=null && mapOld.get(riga.Id).Promozione__c!= riga.Promozione__c ))){
                righeWithPromoList.add(riga);
                promoId.add(riga.Promozione__c);
            } else if(riga.Id!=null && riga.Promozione__c==null && mapOld.get(riga.Id).Promozione__c!=null ){
                riga.Z_QuotaSpesa__c = '';
                riga.Z_EnteSpesa__c = '';
            }
        }

        if(!righeWithPromoList.isEmpty() && !promoId.isEmpty()){//MRicotta Problemi query 06/05/2021
            List<Campaign> promoList = [SELECT Id, Z_QuotaSpesaAttribuire__c, Z_ente_attrib_spesa__c FROM Campaign WHERE Id in :promoId];
            for(Campaign promo : promoList){
                for(Z_Righe_MDN__c riga : righeWithPromoList){
                    if(riga.Promozione__c==promo.Id){
                        riga.Z_QuotaSpesa__c = promo.Z_QuotaSpesaAttribuire__c;
                        riga.Z_EnteSpesa__c = promo.Z_ente_attrib_spesa__c;
                    }
                }
            }
        } else {
            System.debug('Nessun popolamento campi valido per queste righe');
        }
    }
    
    //03/03/2022:ABorsani:added to avoid rounding BICSWT-1279 TRATTIVA - Recupero Stimato non corretto verso esic
    public static void checkFieldRounding(List<Z_Righe_MDN__c> listNew, Map<Id,Z_Righe_MDN__c> mapOld){
    
        Z_Righe_MDN__c oldRiga;
        Decimal oldValue, newValue, absDiff;
        integer scaleFattTargFam = Z_Righe_MDN__c.Z_Fatt_Target_Famiglia__c.getDescribe().getScale();
        
        for(Z_Righe_MDN__c rigaNew: listNew){
            
            oldRiga = mapOld.get(rigaNew.Id);
            system.debug('### '+CLASS_NAME+'.checkFieldRounding rigaNew.IsQMCFromPrev__c '+rigaNew.IsQMCFromPrev__c);
            if(rigaNew.IsQMCFromPrev__c){
    
                oldValue        = rigaNew.Z_Fatt_Target_Famiglia__c;
                newValue        = oldRiga.Z_Fatt_Target_Famiglia__c;
                
                system.debug('### '+CLASS_NAME+'.checkFieldRounding oldValue '+oldValue+' - newValue '+newValue);
                
                if(newValue!=oldValue){
    
                    absDiff = Math.abs(newValue-oldValue);
                    system.debug('### '+CLASS_NAME+'.checkFieldRounding oldValue '+oldValue+' - newValue '+newValue +
                                ' - absDiff '+ absDiff);
                    
                    if(absDiff<1){
                        rigaNew.Z_Fatt_Target_Famiglia__c = oldRiga.Z_Fatt_Target_Famiglia__c;
                    }
                }
            }
        }
    }
    //

    public static void valorizzaFatturati(List<Z_Righe_MDN__c> listNew, Map<Id,Z_Righe_MDN__c> mapOld) {

        system.debug('valorizzaFatturati listNew ' + listNew);
        Map<Id,String> mapTrattCanale = new Map<Id,String>();
        Map<Id,String> mapTrattFamArt = new Map<Id,String>();
        Map<Id,String> mapTrattTipo = new Map<Id,String>();
        Map<Id,String> mapTrattModRecupero= new Map<Id,String>();
        //Map<Id,Boolean> mapTrattOne = new Map<Id,Boolean>();
        
        List<Trattativa__c> listTratt = new List<Trattativa__c>();
        List<Z_Righe_MDN__c> listUpdate = new List<Z_Righe_MDN__c>();
        Set<Id> setTrattId = new Set<Id>();
        
        for(Z_Righe_MDN__c myRiga: listNew){
            setTrattId.add(myRiga.Trattativa__c);
        }

        if(!setTrattId.isEmpty()){
            
            listTratt = [SELECT Id,Canale__c,Famiglia_Articolo__c,Tipo_Trattativa__c,
                                /*TrattativaOneShot__c, BICSWITCHON , il flag non verrà più utilizzato*/
                                Modalita_Recupero__c
                        FROM    Trattativa__c
                        WHERE   Id IN: setTrattId];
        }
        
        for(Trattativa__c myTratt : listTratt){
            //mapTrattOne.put(myTratt.Id,myTratt.TrattativaOneShot__c);
            mapTrattCanale.put(myTratt.Id,myTratt.Canale__c);
            mapTrattFamArt.put(myTratt.Id,myTratt.Famiglia_Articolo__c);
            mapTrattTipo.put(myTratt.Id,myTratt.Tipo_Trattativa__c);
            mapTrattModRecupero.put(myTratt.Id,myTratt.Modalita_Recupero__c);
        }
    
        Z_Righe_MDN__c oldRiga;
        
        for(Z_Righe_MDN__c myRiga: listNew){
            
            Boolean toUpdate    =   false;
            Z_Righe_MDN__c myCurrentRiga = new Z_Righe_MDN__c(Id = myRiga.Id);
            
            system.debug('VariabiliStatiche.mdnFatturatiValorizzatiInInsert ' + VariabiliStatiche.mdnFatturatiValorizzatiInInsert);
            
            if(mapOld != null){//update
                
                if(!VariabiliStatiche.mdnFatturatiValorizzatiInInsert.contains(myRiga.Id)){
    
                    oldRiga = mapOld.get(myRiga.Id);
                    
                    system.debug('LATRAP myCurrentRiga sono in edit ' + myCurrentRiga);
                    //if(myRiga.Z_Mrg_GG_standard__c!=mapOld.get(myRiga.Id).Z_Mrg_GG_standard__c){
                    
                    if( myRiga.Z_Sconto_Base__c != oldRiga.Z_Sconto_Base__c
                            || myRiga.Z_Articolo__c != oldRiga.Z_Articolo__c
                            || myRiga.Z_Quantit_Target__c != oldRiga.Z_Quantit_Target__c
                            || myRiga.Z_Prezzo_RR__c != oldRiga.Z_Prezzo_RR__c
                            || myRiga.Z_Fatt_Target_Famiglia__c != oldRiga.Z_Fatt_Target_Famiglia__c
                            || myRiga.Z_Sconto__c != oldRiga.Z_Sconto__c
                            || myRiga.Z_Scost_Listini__c != oldRiga.Z_Scost_Listini__c
                            || myRiga.Z_Sconto_GG__c != oldRiga.Z_Sconto_GG__c
                            || myRiga.Z_Prezzo_GG_st__c != oldRiga.Z_Prezzo_GG_st__c){

                        system.debug('LATRAP myCurrentRiga sono in edit 1 ' + myCurrentRiga);
                        system.debug('### RigheMDN.valorizzaFatturati myRiga.Z_Sconto_Base__c   '+myRiga.Z_Sconto_Base__c+
                                    '\n - oldRiga.Z_Sconto_Base__c                '+oldRiga.Z_Sconto_Base__c+
                                    '\n - myRiga.Z_Articolo__c      '+myRiga.Z_Articolo__c+
                                    '\n - oldRiga.Z_Articolo__c     '+oldRiga.Z_Articolo__c+
                                    '\n - myRiga.Z_Quantit_Target__c    '+myRiga.Z_Quantit_Target__c+'' +
                                    '\n - oldRiga.Z_Quantit_Target__c   '+oldRiga.Z_Quantit_Target__c+
                                    '\n - myRiga.Z_Prezzo_RR__c     '+myRiga.Z_Prezzo_RR__c +
                                    '\n - oldRiga.Z_Prezzo_RR__c    '+oldRiga.Z_Prezzo_RR__c+
                                    '\n - myRiga.Z_Fatt_Target_Famiglia__c  '+myRiga.Z_Fatt_Target_Famiglia__c+
                                    '\n - oldRiga.Z_Fatt_Target_Famiglia__c '+oldRiga.Z_Fatt_Target_Famiglia__c+
                                    '\n - myRiga.Z_Sconto__c    '+myRiga.Z_Sconto__c+
                                    '\n - oldRiga.Z_Sconto__c   '+oldRiga.Z_Sconto__c+
                                    '\n - myRiga.Z_Scost_Listini__c     '+myRiga.Z_Scost_Listini__c+
                                    '\n - oldRiga.Z_Scost_Listini__c    '+oldRiga.Z_Scost_Listini__c+
                                    '\n - myRiga.Z_Sconto_GG__c     '+myRiga.Z_Sconto_GG__c+
                                    '\n - oldRiga.Z_Sconto_GG__c    '+oldRiga.Z_Sconto_GG__c+
                                    '\n - myRiga.Z_Prezzo_GG_st__c  '+myRiga.Z_Prezzo_GG_st__c+
                                    '\n - oldRiga.Z_Prezzo_GG_st__c '+oldRiga.Z_Prezzo_GG_st__c
                        );

                        myCurrentRiga.Z_Marg_Rivisto__c = myRiga.Z_Mrg_GG_standard__c;toUpdate=true;

                    }
                    //if(myRiga.Z_Recupero_Effettivo__c!=oldRiga.Z_Recupero_Effettivo__c){
                    if(myRiga.Z_Fatt_eff__c!=oldRiga.Z_Fatt_eff__c
                            || myRiga.Z_Fatt_Target_Famiglia__c!=oldRiga.Z_Fatt_Target_Famiglia__c
                            || myRiga.Z_Fatt_target_articolo__c!=oldRiga.Z_Fatt_target_articolo__c
                            || myRiga.Z_Sconto_Base__c!=oldRiga.Z_Sconto_Base__c
                            || myRiga.Z_Fatt_target2__c!=oldRiga.Z_Fatt_target2__c
                            || myRiga.Z_Fatt_Pot__c!=oldRiga.Z_Fatt_Pot__c
                            || myRiga.Z_Quantit_Target__c!=oldRiga.Z_Quantit_Target__c
                            || myRiga.Z_Recupero_Effettivo__c!=oldRiga.Z_Recupero_Effettivo__c
                            || myRiga.Z_Contributo__c!=oldRiga.Z_Contributo__c){

                        system.debug('### RigheMDN.valorizzaFatturati myRiga.Z_Fatt_eff__c   '+myRiga.Z_Fatt_eff__c+
                                '\n - oldRiga.Z_Fatt_eff__c               '+oldRiga.Z_Fatt_eff__c+
                                '\n - myRiga.Z_Fatt_Target_Famiglia__c  '+myRiga.Z_Fatt_Target_Famiglia__c+
                                '\n - oldRiga.Z_Fatt_Target_Famiglia__c '+oldRiga.Z_Fatt_Target_Famiglia__c+
                                '\n - myRiga.Z_Fatt_target_articolo__c  '+myRiga.Z_Fatt_target_articolo__c+'' +
                                '\n - oldRiga.Z_Fatt_target_articolo__c '+oldRiga.Z_Fatt_target_articolo__c+
                                '\n - myRiga.Z_Sconto_Base__c   '+myRiga.Z_Sconto_Base__c +
                                '\n - oldRiga.Z_Sconto_Base__c  '+oldRiga.Z_Sconto_Base__c+
                                '\n - myRiga.Z_Fatt_target2__c  '+myRiga.Z_Fatt_target2__c+
                                '\n - oldRiga.Z_Fatt_target2__c '+oldRiga.Z_Fatt_target2__c+
                                '\n - myRiga.Z_Fatt_Pot__c  '+myRiga.Z_Fatt_Pot__c+
                                '\n - oldRiga.Z_Fatt_Pot__c '+oldRiga.Z_Fatt_Pot__c+
                                '\n - myRiga.Z_Quantit_Target__c    '+myRiga.Z_Quantit_Target__c+
                                '\n - oldRiga.Z_Quantit_Target__c   '+oldRiga.Z_Quantit_Target__c+
                                '\n - myRiga.Z_Recupero_Effettivo__c    '+myRiga.Z_Recupero_Effettivo__c+
                                '\n - oldRiga.Z_Recupero_Effettivo__c   '+oldRiga.Z_Recupero_Effettivo__c+
                                '\n - myRiga.Z_Contributo__c    '+myRiga.Z_Contributo__c+
                                '\n - oldRiga.Z_Contributo__c   '+oldRiga.Z_Contributo__c
                        );

                        decimal sconto = 0;
                        decimal fattEff = 0;
                        decimal recuperoGG = 0;
                        decimal recuperoCF = 0;
                        decimal recuperoStimOut = 0;
                        decimal contributo = 0;
                        decimal recuperoStimIn = 0;
                        if(myRiga.Z_Contributo__c!=null)    contributo      = myRiga.Z_Contributo__c;
                        if(myRiga.Z_Sconto_Base__c!=null)   sconto          = myRiga.Z_Sconto_Base__c;
                        if(myRiga.Z_Fatt_eff__c!=null)      fattEff         = myRiga.Z_Fatt_eff__c;
                        if(myRiga.Z_Recupero_GG__c!=null)   recuperoGG      = myRiga.Z_Recupero_GG__c;
                        if(myRiga.Z_RecuperoCF__c!=null)    recuperoCF      = myRiga.Z_RecuperoCF__c;
                        if(myRiga.Z_Rec_Stim_out__c!=null)  recuperoStimOut = myRiga.Z_Rec_Stim_out__c;
                        if(myRiga.Z_Rec_Stim_in__c!=null)   recuperoStimIn  = myRiga.Z_Rec_Stim_in__c;

                        system.debug('### RigheMDN.valorizzaFatturati sconto '+sconto+' - fattEff '+fattEff+
                                    ' - recuperoGG '+recuperoGG+' - recuperoCF '+recuperoCF+' - recuperoStimOut '+recuperoStimOut+
                                    ' - recuperoStimIn '+recuperoStimIn);

                        if(myRiga.Z_Contributo__c!=oldRiga.Z_Contributo__c && myRiga.Z_Contributo__c != null){
                            //if(mapTrattOne.get(myRiga.Trattativa__c)){
                            myCurrentRiga.Recupero_effettivo__c = contributo.setScale(4);//BICSWITCHON aggiunto setScale
                            myCurrentRiga.Recupero_Stimato__c = contributo;
                        }
                        else{
                            if(mapTrattCanale.get(myRiga.Trattativa__c)=='Sell in'){

                                //extrasconto - materiale omaggio
                                if(mapTrattTipo.get(myRiga.Trattativa__c)=='04' && (mapTrattModRecupero.get(myRiga.Trattativa__c)=='MR01' || mapTrattModRecupero.get(myRiga.Trattativa__c)=='MR04')) {
                                    myCurrentRiga.Recupero_effettivo__c  = recuperoStimIn.setScale(4);//BICSWITCHON aggiunto setScale;
                                } else {
                                    myCurrentRiga.Recupero_effettivo__c = ((sconto/100)*fattEff).setScale(4);//BICSWITCHON aggiunto setScale;
                                }
                            }
                            else{
                                if(mapTrattTipo.get(myRiga.Trattativa__c)=='05'){myCurrentRiga.Recupero_effettivo__c = recuperoGG.setScale(4);/*BICSWITCHON aggiunto setScale*/}
                                else if(mapTrattTipo.get(myRiga.Trattativa__c)=='08'){myCurrentRiga.Recupero_effettivo__c = recuperoCF.setScale(4);/*BICSWITCHON aggiunto setScale*/}
                                else{myCurrentRiga.Recupero_effettivo__c = recuperoStimOut.setScale(4);/*BICSWITCHON aggiunto setScale*/}
                            }
                        }
                        myCurrentRiga.RecuperoPotenziale__c = myRiga.Z_Rec_Pot__c;

                        toUpdate=true;


                        system.debug('LATRAP myCurrentRiga sono in edit 2 ' + myCurrentRiga);
                    }
                    
                    if(mapTrattTipo.get(myRiga.Trattativa__c)=='10'){
                        if(myRiga.Z_NettospecMF__c!=oldRiga.Z_NettospecMF__c || myRiga.Z_Quantit_Target__c!=oldRiga.Z_Quantit_Target__c){
                            //if(myRiga.Z_TotNettospecMF__c!=oldRiga.Z_TotNettospecMF__c){
                            myCurrentRiga.Fatturato_Target__c = myRiga.Z_TotNettospecMF__c; toUpdate=true;
                        }


                        system.debug('LATRAP myCurrentRiga sono in edit 3 ' + myCurrentRiga);
                    }
                    else{
                        if(mapTrattFamArt.get(myRiga.Trattativa__c)=='Articolo'){

                            if(myRiga.Z_Prezzo_GG_st__c != oldRiga.Z_Prezzo_GG_st__c
                                    || myRiga.Z_Sconto_GG__c != oldRiga.Z_Sconto_GG__c
                                    || myRiga.Z_Prezzo_RR__c != oldRiga.Z_Prezzo_RR__c
                                    || myRiga.Z_Quantit_Target__c != oldRiga.Z_Quantit_Target__c
                                    || myRiga.Z_Sconto__c != oldRiga.Z_Sconto__c){

                                //if(myRiga.Z_Fatt_Sconto_Finale__c!=mapOld.get(myRiga.Id).Z_Fatt_Sconto_Finale__c){
                                myCurrentRiga.Fatturato_Target__c = myRiga.Z_Fatt_Sconto_Finale__c; toUpdate=true;
                            }

                            system.debug('LATRAP myCurrentRiga sono in edit 4 ' + myCurrentRiga);
                        }
                        else if(mapTrattFamArt.get(myRiga.Trattativa__c)=='Famiglia'){

                            if(myRiga.Z_Fatt_Target_Famiglia__c != oldRiga.Z_Fatt_Target_Famiglia__c
                                    || myRiga.Z_Quantit_Target__c != oldRiga.Z_Quantit_Target__c
                                    || myRiga.Z_Prezzo_RR__c != oldRiga.Z_Prezzo_RR__c
                                    || myRiga.Z_Prezzo_GG_st__c != oldRiga.Z_Prezzo_GG_st__c
                                    || myRiga.Z_Sconto_GG__c != oldRiga.Z_Sconto_GG__c){

                                //if(myRiga.Z_Fatt_Target__c!=mapOld.get(myRiga.Id).Z_Fatt_Target__c){

                                myCurrentRiga.Fatturato_Target__c = myRiga.Z_Fatt_Target__c;

                                if(mapTrattTipo.get(myRiga.Trattativa__c)=='04' && (mapTrattModRecupero.get(myRiga.Trattativa__c)=='MR01')){ //LaTrap: BICSWT-804
                                    myCurrentRiga.Z_Fatt_eff__c = myCurrentRiga.Fatturato_Target__c;
                                }

                                toUpdate=true;
                            }

                            system.debug('LATRAP myCurrentRiga sono in edit 5 ' + myCurrentRiga);
                        }
                    }

                    if(myRiga.Z_Contributo__c==null){
                        
                        if(mapTrattTipo.get(myRiga.Trattativa__c)=='08'){

                            if(myRiga.Z_Sconto_Base__c!=oldRiga.Z_Sconto_Base__c || myRiga.Z_Sconto__c!=oldRiga.Z_Sconto__c
                                    || myRiga.Z_Articolo__c!=oldRiga.Z_Articolo__c || myRiga.Z_Margine_GG__c!=oldRiga.Z_Margine_GG__c
                                    || myRiga.Z_RicaricaGG__c!=oldRiga.Z_RicaricaGG__c || myRiga.Z_NettospecMF__c!=oldRiga.Z_NettospecMF__c
                                    || myRiga.Z_Fatt_Target_Famiglia__c!=oldRiga.Z_Fatt_Target_Famiglia__c || myRiga.Z_Prezzo_RR__c!=oldRiga.Z_Prezzo_RR__c
                                    || myRiga.Z_Quantit_Target__c!=oldRiga.Z_Quantit_Target__c || myRiga.Z_Prezzo_GG_st__c!=oldRiga.Z_Prezzo_GG_st__c
                                    || myRiga.Z_Sconto_GG__c!=oldRiga.Z_Sconto_GG__c || myRiga.Z_Scost_Listini__c!=oldRiga.Z_Scost_Listini__c){

                                //if(myRiga.Z_RecuperoCF__c!=mapOld.get(myRiga.Id).Z_RecuperoCF__c){
                                myCurrentRiga.Recupero_Stimato__c = myRiga.Z_RecuperoCF__c.setScale(4);/*BICSWITCHON aggiunto setScale*/

                                toUpdate=true;

                                system.debug('LATRAP myCurrentRiga sono in edit 6 ' + myCurrentRiga);
                            }
                        }
                        else{
                            if(mapTrattCanale.get(myRiga.Trattativa__c)=='Sell in'){
                                if(myRiga.Z_Margine_GG__c!=oldRiga.Z_Margine_GG__c || myRiga.Z_RicaricaGG__c!=oldRiga.Z_RicaricaGG__c
                                        || myRiga.Z_NettospecMF__c!=oldRiga.Z_NettospecMF__c || myRiga.Z_Prezzo_GG_st__c!=oldRiga.Z_Prezzo_GG_st__c
                                        || myRiga.Z_Sconto_GG__c!=oldRiga.Z_Sconto_GG__c || myRiga.Z_Quantit_Target__c!=oldRiga.Z_Quantit_Target__c
                                        || myRiga.Z_Sconto_Base__c!=oldRiga.Z_Sconto_Base__c || myRiga.Z_Fatt_target2__c!=oldRiga.Z_Fatt_target2__c
                                        || myRiga.Z_Fatt_Target_Famiglia__c!=oldRiga.Z_Fatt_Target_Famiglia__c || myRiga.Z_Prezzo_RR__c!=oldRiga.Z_Prezzo_RR__c
                                        || myRiga.Z_Contributo__c!=oldRiga.Z_Contributo__c){

                                    //if(myRiga.Z_Rec_Stim_in__c!=mapOld.get(myRiga.Id).Z_Rec_Stim_in__c){
                                    myCurrentRiga.Recupero_Stimato__c = myRiga.Z_Rec_Stim_in__c.setScale(4);/*BICSWITCHON aggiunto setScale*/ toUpdate=true;

                                    system.debug('LATRAP myCurrentRiga sono in edit 7 ' + myCurrentRiga);
                                }
                            }
                            else if(mapTrattCanale.get(myRiga.Trattativa__c)=='Sell out'){
                                if(myRiga.Z_Contributo__c==null && (myRiga.Z_Prezzo_GG_st__c!=oldRiga.Z_Prezzo_GG_st__c
                                        || myRiga.Z_Sconto_GG__c!=oldRiga.Z_Sconto_GG__c
                                        || myRiga.Z_Quantit_Target__c!=oldRiga.Z_Quantit_Target__c
                                        || myRiga.Z_Prezzo_RR__c!=oldRiga.Z_Prezzo_RR__c
                                        || myRiga.Z_Fatt_Target_Famiglia__c!=oldRiga.Z_Fatt_Target_Famiglia__c
                                        || myRiga.Z_Sconto__c!=oldRiga.Z_Sconto__c
                                        || myRiga.Z_RicaricaGG__c!=oldRiga.Z_RicaricaGG__c
                                        || myRiga.Z_NettospecMF__c!=oldRiga.Z_NettospecMF__c
                                        || myRiga.Z_Margine_GG__c!=oldRiga.Z_Margine_GG__c
                                        || myRiga.Z_Sconto1__c!=oldRiga.Z_Sconto1__c
                                        || myRiga.Z_Marg_Rivisto__c!=oldRiga.Z_Marg_Rivisto__c
                                        || myRiga.Z_Scost_Listini__c!=oldRiga.Z_Scost_Listini__c
                                        || myRiga.Z_Rec_Stim_out__c!=oldRiga.Z_Rec_Stim_out__c
                                        || myRiga.Z_Articolo__c!=oldRiga.Z_Articolo__c)){
                                    //if(myRiga.Z_Rec_Stim_out__c!=oldRiga.Z_Rec_Stim_out__c){
                                    myCurrentRiga.Recupero_Stimato__c = myRiga.Z_Rec_Stim_out__c != null ? myRiga.Z_Rec_Stim_out__c.setScale(4) : null;/*BICSWITCHON aggiunto setScale*///BUGFIX Dettaglio Righe
                                    toUpdate=true;

                                    system.debug('LATRAP 5 - setto i recuperi: ' + myCurrentRiga.Recupero_effettivo__c + ' ' + myCurrentRiga.Recupero_Stimato__c);
                                }
                            }
                        }
                    }
                    system.debug('myCurrentRiga myRiga ' + myRiga);
                }
            }
            else{//insert
                
                system.debug('insert riga mdn myRiga.Z_Contributo__c ' + myRiga.Z_Contributo__c);
                toUpdate=true;
                myCurrentRiga.Z_Marg_Rivisto__c = myRiga.Z_Mrg_GG_standard__c;
                decimal sconto = 0;
                decimal fattEff = 0;
                decimal recuperoGG = 0;
                decimal recuperoCF = 0;
                decimal recuperoStimOut = 0;
                decimal contributo = 0;


                decimal prezzoGG = myRiga.Z_Prezzo_GG_st__c!=null? myRiga.Z_Prezzo_GG_st__c : 0;
                decimal scontoGG = myRiga.Z_Sconto_GG__c!=null? myRiga.Z_Sconto_GG__c : 0;
                decimal nettoSpecGG = myRiga.Z_NettospecGG__c!=null? myRiga.Z_NettospecGG__c : 0;
                decimal prezzoRR = myRiga.Z_Prezzo_RR__c!=null? myRiga.Z_Prezzo_RR__c : 0;
                decimal scontoBase = myRiga.Z_Sconto_Base__c!=null? myRiga.Z_Sconto_Base__c : 0;
                decimal fattTargetFam = myRiga.Z_Fatt_Target_Famiglia__c!=null? myRiga.Z_Fatt_Target_Famiglia__c : 0;
                decimal fattTargetArt = myRiga.Z_Fatt_target_articolo__c!=null? myRiga.Z_Fatt_target_articolo__c : 0;
                decimal scontoDem = myRiga.Z_Sconto__c!=null? myRiga.Z_Sconto__c : 0;
                decimal scostList = myRiga.Z_Scost_Listini__c!=null? myRiga.Z_Scost_Listini__c : 0;
                decimal scontoFinale = myRiga.Z_Fatt_Sconto_Finale__c!=null? myRiga.Z_Fatt_Sconto_Finale__c : 0;
                decimal margGGStandar = myRiga.Z_Mrg_GG_standard__c!=null? myRiga.Z_Mrg_GG_standard__c : 0;
                decimal margRivisto = myRiga.Z_Marg_Rivisto__c!=null? myRiga.Z_Marg_Rivisto__c : 0;
                decimal quantTarget = myRiga.Z_Quantit_Target__c!=null? myRiga.Z_Quantit_Target__c : 1;

                if(myRiga.Z_Contributo__c!=null) contributo = myRiga.Z_Contributo__c;
                if(myRiga.Z_Sconto_Base__c!=null) sconto = myRiga.Z_Sconto_Base__c;
                if(myRiga.Z_Fatt_eff__c!=null) fattEff = myRiga.Z_Fatt_eff__c;
                if(myRiga.Z_Recupero_GG__c!=null) recuperoGG = myRiga.Z_Recupero_GG__c;
                if(myRiga.Z_RecuperoCF__c!=null) recuperoCF = myRiga.Z_RecuperoCF__c;
                if(myRiga.Z_Rec_Stim_out__c!=null) recuperoStimOut = myRiga.Z_Rec_Stim_out__c;


                system.debug('recuperoStimOut ' + recuperoStimOut);

                decimal recStimOut = 0;

                if(mapTrattCanale.get(myRiga.Trattativa__c)=='Sell out') {
                    if (mapTrattTipo.get(myRiga.Trattativa__c) == '10') {
                        if (prezzoGG > 0) {
                            recStimOut = ((prezzoGG * (1 - scontoGG / 100)) - nettoSpecGG) * quantTarget;
                        } else {
                            recStimOut = 0;
                        }
                    } else if (mapTrattTipo.get(myRiga.Trattativa__c) == '12') {

                        if(mapTrattFamArt.get(myRiga.Trattativa__c)=='Articolo'){
                            recStimOut = (quantTarget * prezzoRR)*((scontoDem/100) -(scontoBase/100));
                            //recStimOut = (quantTarget * prezzoRR * (1 - scontoDem/100))*(scontoDem/100 -scontoBase/100)/(1-scontoBase/100);
                        } else {
                            recStimOut =  (fattTargetFam/(1 - scontoDem/100)) *((scontoDem/100) -(scontoBase/100));
                            // recStimOut = fattTargetFam * (scontoDem/100 -scontoBase/100)/(1-scontoBase/100);
                        }

                    } else {
                        if(mapTrattFamArt.get(myRiga.Trattativa__c)=='Articolo'){
                            margRivisto = 1-((1-scostList/100)*(1-scontoGG/100)/(1-sconto/100));
                            recStimOut = (fattTargetArt*(1-scostList/100)*(1-scontoGG/100))-((scontoFinale)*(1-margRivisto));
                            System.debug('recupero stimato '+fattTargetArt+' '+ scostList+' '+ scontoGG+ ' '+ scontoFinale +' ' +margRivisto);
                        } else {
                            if(myRiga.isQMC__c){
                                recStimOut = fattTargetFam * scontoDem/100;
                            } else {
                                recStimOut = ((fattTargetFam/(1-scontoDem/100 )) *(1-scostList/100)*(1-scontoGG/100))-(fattTargetFam*(1-margGGStandar/100));
                            }

                        }
                    }
                }

                if(recStimOut>0){
                    recStimOut = recStimOut.setScale(4);
                }

                if(myRiga.Z_Contributo__c!=null){
                    //if(mapTrattOne.get(myRiga.Trattativa__c)){

                    myCurrentRiga.Recupero_effettivo__c = myRiga.Z_Contributo__c.setScale(4);/*BICSWITCHON aggiunto setScale*/
                    myCurrentRiga.Recupero_Stimato__c = myRiga.Z_Contributo__c;

                    system.debug('LATRAP 1 - setto i recuperi: ' + myCurrentRiga.Recupero_effettivo__c + ' ' + myCurrentRiga.Recupero_Stimato__c);
                }
                else{
                    if(mapTrattCanale.get(myRiga.Trattativa__c)=='Sell in'){
                        myCurrentRiga.Recupero_effettivo__c = (sconto*fattEff).setScale(4);/*BICSWITCHON aggiunto setScale*/
                    } else{
                        if(mapTrattTipo.get(myRiga.Trattativa__c)=='05'){
                            myCurrentRiga.Recupero_effettivo__c = recuperoGG.setScale(4);/*BICSWITCHON aggiunto setScale*/
                        } else if(mapTrattTipo.get(myRiga.Trattativa__c)=='08'){
                            myCurrentRiga.Recupero_effettivo__c = recuperoCF.setScale(4);/*BICSWITCHON aggiunto setScale*/
                        } else {
                            system.debug('myRiga ' + myRiga);


                            myCurrentRiga.Recupero_effettivo__c = recStimOut.setScale(4);/*BICSWITCHON aggiunto setScale*/ //1
                        }
                    }

                    system.debug('LATRAP 2 - setto i recuperi: ' + myCurrentRiga.Recupero_effettivo__c + ' ' + myCurrentRiga.Recupero_Stimato__c);
                }


                myCurrentRiga.RecuperoPotenziale__c = myRiga.Z_Rec_Pot__c;
                if(mapTrattTipo.get(myRiga.Trattativa__c)=='10'){
                    myCurrentRiga.Fatturato_Target__c = myRiga.Z_TotNettospecMF__c;
                } else {
                    if(mapTrattFamArt.get(myRiga.Trattativa__c)=='Articolo'){
                        myCurrentRiga.Fatturato_Target__c = myRiga.Z_Fatt_Sconto_Finale__c;
                    } else if(mapTrattFamArt.get(myRiga.Trattativa__c)=='Famiglia'){
                        myCurrentRiga.Fatturato_Target__c = myRiga.Z_Fatt_Target__c;
                        if(mapTrattTipo.get(myRiga.Trattativa__c)=='04' && (mapTrattModRecupero.get(myRiga.Trattativa__c)=='MR01')){ //LaTrap: BICSWT-804
                            myCurrentRiga.Z_Fatt_eff__c = myCurrentRiga.Fatturato_Target__c;
                        }
                    }
                }

                if(myRiga.Z_Contributo__c==null){

                    if(mapTrattTipo.get(myRiga.Trattativa__c)=='08'){
                        myCurrentRiga.Recupero_Stimato__c = myRiga.Z_RecuperoCF__c;
                        system.debug('LATRAP 3 - setto i recuperi: ' + myCurrentRiga.Recupero_effettivo__c + ' ' + myCurrentRiga.Recupero_Stimato__c);
                    } else {
                        if(mapTrattCanale.get(myRiga.Trattativa__c)=='Sell in'){
                            myCurrentRiga.Recupero_Stimato__c = myRiga.Z_Rec_Stim_in__c;
                        } else if(mapTrattCanale.get(myRiga.Trattativa__c)=='Sell out'){



                            myCurrentRiga.Recupero_Stimato__c = recStimOut;
                        }
                        system.debug('LATRAP 4 - setto i recuperi: ' + myCurrentRiga.Recupero_effettivo__c + ' ' + myCurrentRiga.Recupero_Stimato__c);
                    }
                }
                List<Id> righeLavorate = VariabiliStatiche.mdnFatturatiValorizzatiInInsert;
                righeLavorate.add(myCurrentRiga.Id);
                VariabiliStatiche.mdnFatturatiValorizzatiInInsert = righeLavorate;
            }
            if(toUpdate){
                system.debug(' myCurrentRiga toUpdate ' + myCurrentRiga);
                listUpdate.add(myCurrentRiga);
            }
        }
        if(!listUpdate.isEmpty()){

            update listUpdate;

        }
    }


    //Determina per le trattative 06 Extrasconto il numero di macrofamiglie, per consentire il cumulo.
    //Qualora vi sia 1 sola macrofamiglia, il cumulo potrà avvenire altrimenti l'operazione viene inibita
    public static void checkRigheMDN(List<Z_Righe_MDN__c> listNew, Map<Id,Z_Righe_MDN__c> mapOld) {

        Map<Id, List<Z_Righe_MDN__c>> mapTrattRighe = new Map<Id, List<Z_Righe_MDN__c>>();
        Map<Id, Set<Id>> mapTrattMacroFam           = new Map<Id, Set<Id>>();
        Set<Id> trattIDs                            = new Set<Id>();

        // Se esistono, recupero le righeMDN presenti nella trattativa
        for (Z_Righe_MDN__c rigaMDN : listNew) {
            trattIDs.add(rigaMDN.Trattativa__c);
        }
        if (!trattIDs.isEmpty()) {
            for (Z_Righe_MDN__c rigaMDN : [SELECT Id, Trattativa__c, Z_MacroFamiglia__c, Z_Prodotto__c FROM Z_Righe_MDN__c WHERE Trattativa__c IN : trattIDs]) {
                if (!mapTrattRighe.containsKey(rigaMDN.Trattativa__c)) {
                    //E' la prima riga per una trattativa
                    mapTrattRighe.put(rigaMDN.Trattativa__c, new List<Z_Righe_MDN__c>{rigaMDN});
                    ID macroFam = getMacrofamiglia(rigaMDN);
                    mapTrattMacroFam.put(rigaMDN.Trattativa__c, new Set<Id>{macroFam});
                } else {
                    //Esiste almeno una riga per la trattativa
                    mapTrattRighe.get(rigaMDN.Trattativa__c).add(rigaMDN);
                    ID macroFam = getMacrofamiglia(rigaMDN);
                    mapTrattMacroFam.get(rigaMDN.Trattativa__c).add(macroFam);
                }
            }
        }

        // Recupero le nuove righeMDN da inserire nelle trattativa
        for (Z_Righe_MDN__c rigaMDN : listNew) {
            if (!mapTrattRighe.containsKey(rigaMDN.Trattativa__c)) {
                //E' la prima riga per una trattativa
                mapTrattRighe.put(rigaMDN.Trattativa__c, new List<Z_Righe_MDN__c>{rigaMDN});
                ID macroFam = getMacrofamiglia(rigaMDN);
                mapTrattMacroFam.put(rigaMDN.Trattativa__c, new Set<Id>{macroFam});
            } else {
                //Esiste almeno una riga per la trattativa
                mapTrattRighe.get(rigaMDN.Trattativa__c).add(rigaMDN);
                ID macroFam = getMacrofamiglia(rigaMDN);
                mapTrattMacroFam.get(rigaMDN.Trattativa__c).add(macroFam);
            }
        }

        system.debug('*** mapTrattRighe: ' + mapTrattRighe);
        system.debug('*** mapTrattMacroFam: ' + mapTrattMacroFam);

        //Si verifica se le trattative coinvolte sono 06 Extrasconto
        Set<Id> setTrattRighe       = mapTrattRighe.keySet();
        Set<Id> setTratt06Fam       = new Set<Id>();
        Set<Id> setTratt06ArtPrev   = new Set<Id>();

        if(!setTrattRighe.isEmpty()){


            for (Opportunity opp : [select id, Z_Famiglia_Articolo__c
            from Opportunity
            where id in :setTrattRighe
            and Z_Modalita_di_recupero__c=:Cost.MR04
            and Z_Tipo_Negoziazione__c=:Cost.NEGOZIAZIONE_06]) {
                if (opp.Z_Famiglia_Articolo__c == Cost.FAMIGLIA || opp.Z_Famiglia_Articolo__c == Cost.PREVENTIVO) {setTratt06Fam.add(opp.Id);}
                else {setTratt06ArtPrev.add(opp.Id);}
            }
        }
        system.debug('*** setTratt06Fam: ' + setTratt06Fam);
        system.debug('*** setTratt06ArtPrev: ' + setTratt06ArtPrev);

        //Rimozione righe trattative non interessate
        for (Id oppId : setTrattRighe) {
            if (!setTratt06Fam.contains(oppId) && !setTratt06ArtPrev.contains(oppId)) {
                mapTrattRighe.remove(oppId);
                mapTrattMacroFam.remove(oppId);
            }
        }

        system.debug('*** mapTrattRighe: ' + mapTrattRighe);
        system.debug('*** mapTrattMacroFam: ' + mapTrattMacroFam);

        Set<Id> setTrattMacroFam = mapTrattMacroFam.keySet();
        Set<Id> setMacroFam = new Set<Id>();

        for (Id oppId : setTrattMacroFam) {for (Id macroFamId : mapTrattMacroFam.get(oppId)) {setMacroFam.add(macroFamId);}}

        if (!setMacroFam.isEmpty() && setMacroFam.size() > 1) {
            //system.debug('*** ERROR ***');
            integer size = listNew.size();
            for (Integer i = 0; i < size; i++) {listNew.get(i).addError('Per le trattative [06 Lista Recuperi Extrasconto] non è possibile selezionare famiglie o articoli appartenenti a macrofamiglie differenti.');}
        }

    }

    static Id getMacrofamiglia(Z_Righe_MDN__c rigaMDN) {
        return (rigaMDN.Z_Macrofamiglia__c != null ? rigaMDN.Z_Macrofamiglia__c : rigaMDN.Z_Prodotto__c);
    }

    //25/11/2015:ABorsani:gestione numerazione righe MDN, in quanto eSic
    // ammette numeri riga fino a 6 cifre
    public static final integer maxLen = 6;

    //25/11/2015:ABorsani:gestione numerazione righe MDN
    //  NOTA: la numerazione deve essere distinta da quella degli articoli MO per evitare conflitti su eSic
    public static void ordinaRigheMDN(List<Z_Righe_MDN__c> listNew, Map<Id,Z_Righe_MDN__c> mapOld){

        Map<Id, List<Z_Righe_MDN__c>> mapRigheMDN = new Map<Id, List<Z_Righe_MDN__c>>();
        boolean isUpdate = (mapOld!=null);

        //Raggruppamento righe per trattativa
        for(Z_Righe_MDN__c riga: listNew){
            if(String.isBlank(riga.Z_Id_Riga__c) || (isUpdate && riga.Z_Id_Riga__c!=mapOld.get(riga.Id).Z_Id_Riga__c)){
                if(!mapRigheMDN.containsKey(riga.Trattativa__c)){mapRigheMDN.put(riga.Trattativa__c, new List<Z_Righe_MDN__c>{riga});}
                else{mapRigheMDN.get(riga.Trattativa__c).add(riga);}
            }
            else if(String.isBlank(riga.Z_IdRigaUnivoco__c)){Util_RigheMDN.IdRigaUnivoco(riga);}
            //Impostazione codice univoco

        }
        if(!mapRigheMDN.isEmpty()){

            String maxNum, idTrat, tratMaxNum;
            List<Z_Righe_MDN__c> listRigheTmp;
            integer i;
            boolean isPadZero;

            List<AggregateResult> listAR = [select MAX(Z_Id_Riga__c) sMaxNum, MAX(Z_IdRigaNum__c) intMaxNum, Trattativa__c trat
            from Z_Righe_MDN__c
            where Trattativa__c in :mapRigheMDN.keySet()
            group by Trattativa__c];

            for(AggregateResult ar: listAR){

                maxNum = (String) ar.get('sMaxNum');
                idTrat = (String) ar.get('trat');
                system.debug('$$$ maxNum ['+maxNum+']');

                isPadZero   = maxNum.startsWith('0');
                i           = integer.valueOf((decimal)ar.get('intMaxNum'));

                //Rimozione trattativa dalla mappa per identificare se le righe appena inserite siano le prime della trattativa
                // oppure appartengono ad un blocco di dati successivo
                listRigheTmp = mapRigheMDN.remove(idTrat);

                tratMaxNum = String.valueOf(i + listRigheTmp.size());

                for(Z_Righe_MDN__c riga: listRigheTmp){

                    i++;
                    riga.Z_Id_Riga__c = (!isPadZero? (''+i) : String.valueOf(i).leftPad(maxLen).replace(' ','0'));

                    //Impostazione codice univoco
                    Util_RigheMDN.IdRigaUnivoco(riga);

                } //for(Z_Righe_MDN__c riga:
            } //for(AggregateResult ar:

            //Ci sono trattative a cui aggiungono le righe MDN per la prima volta
            if(!mapRigheMDN.isEmpty()){

                for(List<Z_Righe_MDN__c> listRiga: mapRigheMDN.values()){

                    //Per evitare il confilitto con la numerazione degli articoli MO, il contatore parte da 0
                    i = 0;
                    for(Z_Righe_MDN__c riga: listRiga){

                        i++;
                        riga.Z_Id_Riga__c = ''+i;

                        //Impostazione codice univoco
                        Util_RigheMDN.IdRigaUnivoco(riga);
                    }
                }
            } //if(!mapRigheMDN.isEmpty())
        } //if(!mapRigheMDN.isEmpty())
    }
    //18/07/2019 - eclemente: ELIMINAZIONE DELLE RIGHEMDN SOLO SE LA FASE DELLA TRATTATIVA E' IN NEGOZIAZIONE
    public static void deleteRighe(List<Z_Righe_MDN__c> listOld) {
        Set<Id> idTratt = new Set<Id>();
        Map<Id, Z_Righe_MDN__c> mapRighe = new Map<Id, Z_Righe_MDN__c>();
        for(Z_Righe_MDN__c righeMdn : listOld){
            idTratt.add(righeMdn.Trattativa__c);
        }

        List<Trattativa__c> listTratt = [SELECT Id, Fase__c FROM Trattativa__c WHERE Id IN:idTratt];
        for(Trattativa__c tratt : listTratt){
            for(Z_Righe_MDN__c righeMdn : listOld){
                if(tratt.Fase__c != '03'){
                    righeMdn.addError('ATTENZIONE: puoi cancellare le Righe solo se la Trattativa associata è in Fase di Negoziazione!');
                }
            }
        }

    }

    //BICSWITCHON, aggiunto ricalcolo GG anche per EXTRASCONTO
    public static void verificaScontiGG(List<Z_Righe_MDN__c> listNew) {
        Set<id> processaRigheMdnIdSet = new Set<id>();
        Set<id> productIdSet = new Set<id>();
        Set<id> setIdTrattativa = new Set<id>();
        List<Z_Righe_MDN__c> notClonedRowsList = new List<Z_Righe_MDN__c>();

        for(Z_Righe_MDN__c riga : listNew){
            if(riga.CreataDaClone__c){
                productIdSet.add(riga.Z_Prodotto__c);
                processaRigheMdnIdSet.add(riga.Id);
            } else {
                notClonedRowsList.add(riga);
                setIdTrattativa.add(riga.Trattativa__c);
            }

        }

        if(notClonedRowsList.size()>0 ){
            Map<Id,Trattativa__c> trattativaMap = new Map<Id,Trattativa__c>([SELECT Id FROM Trattativa__c WHERE Canale__c='Sell in' AND Modalita_Recupero__c = 'MR04' AND Tipo_Trattativa__c = '04' AND Famiglia_Articolo__c = :Cost.FAMIGLIA AND GG_Punto_Vendita__c!=null AND Id in:setIdTrattativa]);
            for(Z_Righe_MDN__c riga : notClonedRowsList){
                if(trattativaMap.get(riga.Trattativa__c)!=null){
                    productIdSet.add(riga.Z_Prodotto__c);
                    processaRigheMdnIdSet.add(riga.Id);
                }
            }
        }



        if(processaRigheMdnIdSet.size()>0){
            calcolaScontoGG(processaRigheMdnIdSet,productIdSet);
        }
    }

    public static void recuperaListinoPerClonate(List<Z_Righe_MDN__c> listNew) {

        Set<id> processaRigheMdnIdSet = new Set<id>();
        Set<id> productIdSet = new Set<id>();
        List<Z_Righe_MDN__c> processaRigheMdnList = new List<Z_Righe_MDN__c>();
        for(Z_Righe_MDN__c riga : listNew){
            if(riga.CreataDaClone__c){
                processaRigheMdnList.add(riga);
                productIdSet.add(riga.Z_Prodotto__c);
                processaRigheMdnIdSet.add(riga.Id);
            }
        }
        if(!productIdSet.isEmpty()){//MRicotta Problemi query 06/05/2021
            List<Product2> productsList = [SELECT Id, ProductCode, Z_Sottogruppo__r.ProductCode FROM Product2 WHERE Id in:productIdSet];
            Map<Id,Product2> idProductMap = new Map<Id,Product2>();
            for(Product2 prodotto : productsList){
                idProductMap.put(prodotto.Id,prodotto);
            }

            List<PricebookEntry> pricebookEntryList = [SELECT Id, Product2Id, Product2.ProductCode, Pricebook2.Name, UnitPrice, IsActive FROM PricebookEntry WHERE Product2Id in:productIdSet And IsActive = true And Pricebook2.IsActive = true];
            Map<Id,List<PricebookEntry>> idProdbbeListMap = new Map<Id,List<PricebookEntry>>();
            for(Id prodottoId : productIdSet){
                List<PricebookEntry> pbel4product = new List<PricebookEntry>();
                for(PricebookEntry pbe : pricebookEntryList){
                    if(pbe.Product2Id==prodottoId){
                        pbel4product.add(pbe);
                    }
                }
                if(pbel4product.size()>0){
                    idProdbbeListMap.put(prodottoId,pbel4product);
                }

            }

            if(processaRigheMdnList.size()>0){
                for(Z_Righe_MDN__c rigaMDN : processaRigheMdnList) {
                    String product4Ws = idProductMap.get(rigaMDN.Z_Prodotto__c).ProductCode;
                    if(rigaMDN.Z_Articolo__c) {
                        product4Ws = idProductMap.get(rigaMDN.Z_Prodotto__c).Z_Sottogruppo__r.ProductCode;
                    }
                    //List<Decimal> scontoGGList =  calcolaScontoGG(rigaMDN.IdClienteTrattativa__c,product4Ws);
                    //Decimal scontoGG = scontoGGList.size()>0?scontoGGList[0]:0.00;
                    //rigaMDN.Z_Sconto_GG__c = scontoGG!=rigaMDN.Z_Sconto_GG__c?scontoGG:rigaMDN.Z_Sconto_GG__c;


                    for(PricebookEntry listino: idProdbbeListMap.get(rigaMDN.Z_Prodotto__c)){
                        if(listino.Pricebook2.Name.startsWith(Cost.LISTINO_RR) && listino.IsActive)
                            rigaMDN.Z_Prezzo_RR__c = listino.UnitPrice!=rigaMDN.Z_Prezzo_RR__c?listino.UnitPrice:rigaMDN.Z_Prezzo_RR__c;
                        else if(listino.Pricebook2.Name.startsWith(Cost.LISTINO_GG) && listino.IsActive)
                            rigaMDN.Z_Prezzo_GG_st__c = listino.UnitPrice!=rigaMDN.Z_Prezzo_GG_st__c?listino.UnitPrice:rigaMDN.Z_Prezzo_GG_st__c;
                    }
                }

            }
        }
    }

    @future (callout=true)
    public static void calcolaScontoGG(Set<Id> processaRigheMdnIdSet, Set<Id> productIdSet){

        List<Z_Righe_MDN__c> processaRigheMdnList = [SELECT Name, Id,IdClienteTrattativa__c, Z_Prodotto__c, Z_Sconto_GG__c FROM  Z_Righe_MDN__c WHERE Id in:processaRigheMdnIdSet];
        List<Product2> productsList = [SELECT Id,Recordtype.Name, ProductCode, Z_Sottogruppo__c, Z_Sottogruppo__r.ProductCode FROM Product2 WHERE Id in:productIdSet];
        Map<Id,String> idProductMap = new Map<Id,String>();
        for(Product2 prodotto : productsList){
            if(prodotto.Recordtype.Name.equals('Articolo') && prodotto.Z_Sottogruppo__c!=null) {
                idProductMap.put(prodotto.Id,prodotto.Z_Sottogruppo__r.ProductCode);
            } else {
                idProductMap.put(prodotto.Id,prodotto.ProductCode);
            }
        }

        List<WS_Sconti_New.outputScontiGGBic> wsResponseList = new List<WS_Sconti_New.outputScontiGGBic>();
        //system.debug('calcolaScontoGG : ggIdCliente ' + ggIdCliente + ' productCode ' + productCode);
        Boolean success = true;
        String errorMsg = '';
        String sourceElement = '';
        WS_Sconti_New.ClientiPort call_WSScontiNew = new WS_Sconti_New.ClientiPort ();
        WS_Sconti_New.inputScontiGGBic[] listScontiWS = new WS_Sconti_New.inputScontiGGBic[1];
        try {
            List<Custom_Log__c> clogToSave = new List<Custom_Log__c>();
            for (Z_Righe_MDN__c rigaMDN : processaRigheMdnList) {
                //List<WS_Sconti_New.outputScontiGGBic> wsResponseList = new List<WS_Sconti_New.outputScontiGGBic>();
                sourceElement = rigaMDN.Name;
                call_WSScontiNew = new WS_Sconti_New.ClientiPort ();
                Integer codiceCliente = 0;
                Integer codiceSede = 0;

                if (String.isNotBlank(rigaMDN.IdClienteTrattativa__c)) {
                    String[] arrayClienteSede = rigaMDN.IdClienteTrattativa__c.split('-');
                    codiceCliente = Integer.valueOf(arrayClienteSede[0]);
                    codiceSede = Integer.valueOf(arrayClienteSede[1]);
                }
                listScontiWS = new WS_Sconti_New.inputScontiGGBic[1];
                WS_Sconti_New.inputScontiGGBic sconto = new WS_Sconti_New.inputScontiGGBic();
                sconto.codiceCliente = codiceCliente;
                sconto.codiceSede = codiceSede;
                sconto.codiceStruttura = String.valueOf(idProductMap.get(rigaMDN.Z_Prodotto__c));

                System.debug('calcolaScontoGG sconto ' + sconto);
                listScontiWS.add(sconto);
                //ok customLog
                if (!Test.isRunningTest())
                    wsResponseList = call_WSScontiNew.getScontiGGBic(listScontiWS); else
                        wsResponseList = null;
                System.debug('calcolaScontoGG response ' + wsResponseList);

                List<Decimal> responseDecimal = new List<Decimal>();
                if (wsResponseList != null) {
                    for (WS_Sconti_New.outputScontiGGBic scontoFromWS : wsResponseList) {
                        responseDecimal.add(scontoFromWS.sconto != null ? scontoFromWS.sconto : 0);

                    }
                } else {
                    responseDecimal.add(0);

                }

                Decimal scontoGG = responseDecimal.size() > 0 ? responseDecimal[0] : 0.00;
                rigaMDN.Z_Sconto_GG__c = scontoGG != rigaMDN.Z_Sconto_GG__c ? scontoGG : rigaMDN.Z_Sconto_GG__c;
                Decimal scontoFinale = (1- ( 1/ ((rigaMDN.Z_RecCumStim__c/ (rigaMDN.Z_Fatt_Target_Famiglia__c * (1- rigaMDN.Z_Scost_Listini__c/100)* (1- rigaMDN.Z_Sconto_GG__c/100)))+(1/(1-rigaMDN.Z_Sconto_Base__c/100))) ) )*100;
                Integer scaleScontoFinale = Z_Righe_MDN__c.Z_Sconto__c.getDescribe().getScale();
                rigaMDN.Z_Sconto__c = Util_Decimal.arrotondaValore(scontoFinale, scaleScontoFinale, true);

                Custom_Log__c clog = CustomLog.logDBGenerate(success, 'RigheMDN.calcolaScontoGG (Trigger)', 'WS_Sconti_New', errorMsg, JSON.serialize(listScontiWS), JSON.serialize(wsResponseList),sourceElement );
                clogToSave.add(clog);
            }
            CustomLog.traceGeneratedLogs(clogToSave);
            update processaRigheMdnList;
        }catch (Exception e) {
            success = false;
            errorMsg = e.getMessage() + '\nStack Trace: ' + e.getStackTraceString();
            CustomLog.logDBresult(false, 'RigheMDN.calcolaScontoGG(Trigger)', 'WS_Sconti_New', errorMsg, JSON.serialize(listScontiWS), JSON.serialize(wsResponseList), sourceElement);
        }
    }

    //POC2 BICSWITCHON controllo sulle modalità di recupero ammesse sui prodotti
    public static void checkMr4Products(List<Z_Righe_MDN__c> listNew, Map<Id,Z_Righe_MDN__c> mapOld) {
        Set<Id> idProductsSet = new Set<Id>();
        Set<Id> idTrattativaSet =  new Set<Id>();
        for(Z_Righe_MDN__c riga : listNew){
            if(riga.Z_Prodotto__c!=null) {
                idProductsSet.add(riga.Z_Prodotto__c);
                idTrattativaSet.add(riga.Trattativa__c);
            }
        }
        if(idProductsSet.size()>0){
            Map<Id,Trattativa__c> trattativaMap = new Map<Id, Trattativa__c>([SELECT Id, Modalita_Recupero__c FROM Trattativa__c WHERE Id in:idTrattativaSet]);
            Map<Id,Product2> productMap = new Map<Id, Product2>([SELECT Id, MrAbilitate__c, Z_Sottogruppo__r.MrAbilitate__c, Name FROM Product2 WHERE Id in:idProductsSet]);

            Map<String, String> mapModalitaRecupero = new Map<String, String>();
            Schema.DescribeFieldResult fieldResult = Trattativa__c.Modalita_Recupero__c.getDescribe();
            List<Schema.PicklistEntry> ple2 = fieldResult.getPicklistValues();
            for (Schema.PicklistEntry a : ple2) {
                mapModalitaRecupero.put(a.getValue(), a.getLabel());
            }

            for(Z_Righe_MDN__c riga : listNew){
                if((productMap.get(riga.Z_Prodotto__c).MrAbilitate__c!=null && !productMap.get(riga.Z_Prodotto__c).MrAbilitate__c.contains(trattativaMap.get(riga.Trattativa__c).Modalita_Recupero__c)) ||
                        (productMap.get(riga.Z_Prodotto__c).Z_Sottogruppo__c!=null &&
                                !productMap.get(riga.Z_Prodotto__c).Z_Sottogruppo__r.MrAbilitate__c.contains(trattativaMap.get(riga.Trattativa__c).Modalita_Recupero__c))){

                    riga.addError(' ' + productMap.get(riga.Z_Prodotto__c).Name + ': ' + Label.ProductsNotInMR + ' "' + mapModalitaRecupero.get(trattativaMap.get(riga.Trattativa__c).Modalita_Recupero__c) + '"');
                }
            }
        }

    }
    //POC2 BICSWITCHON controllo sulle compatibilità tra squadre sui prodotti e famiglia negoziazione
    public static void checkCSFNProducts(List<Z_Righe_MDN__c> listNew, Map<Id,Z_Righe_MDN__c> mapOld) {
        Set<Id> idProductsSet = new Set<Id>();
        Set<Id> idTrattativaSet =  new Set<Id>();
        Set<Id> idRowsSet =  new Set<Id>();

        for(Z_Righe_MDN__c riga : listNew){
            if(riga.Z_Prodotto__c!=null){
                idProductsSet.add(riga.Z_Prodotto__c);
                idTrattativaSet.add(riga.Trattativa__c);

                idRowsSet.add(riga.id);
            }

        }

        if(idTrattativaSet.size()>0){

            Map<Id,Trattativa__c> trattativaMap = new Map<Id, Trattativa__c>([SELECT Id, GG_Punto_Vendita__c, Opportunita__c, Opportunita__r.RecordTypeName__c, Opportunita__r.RecordTypeDevName__c, Modalita_Recupero__c FROM Trattativa__c WHERE Id in:idTrattativaSet]);




            List<Z_Righe_MDN__c> allMDN = new List<Z_Righe_MDN__c>([SELECT id, Trattativa__c, Trattativa__r.GG_Punto_Vendita__c, Trattativa__r.GG_Punto_Vendita__r.FamiglieFattCentralizzata__c, Z_Prodotto__c,  Z_Prodotto__r.CompatibilitaSquadre__c, Z_Prodotto__r.Z_Sottogruppo__r.CompatibilitaSquadre__c, Z_Prodotto__r.ProductCode, Z_Prodotto__r.Z_Sottogruppo__r.ProductCode, Z_Prodotto__r.Z_Macrofamiglia__c, Z_Prodotto__r.Z_Macrofamiglia__r.ProductCode from Z_Righe_MDN__c WHERE Trattativa__c in :idTrattativaSet]); //recupero le righe già presenti
            system.debug('%$% allMDN ' + allMDN!=null);
            system.debug('%$% allMDN size ' + allMDN.size());
            if(allMDN.size()>0){
                Map<Id,Z_Righe_MDN__c> idTrattRow = new Map<Id,Z_Righe_MDN__c>();
                Set<Id> idGGSet = new Set<Id>();
                for(Z_Righe_MDN__c riga : allMDN){
                    idProductsSet.add(riga.Z_Prodotto__c);
                    idTrattRow.put(riga.Trattativa__c,riga);
                    idGGSet.add(trattativaMap.get(riga.Trattativa__c).GG_Punto_Vendita__c);
                }
                system.debug('%$% idGGSet ' + idGGSet);
                Map<Id,Account> accountMap = new Map<Id, Account>();
                if(!idGGSet.isEmpty()){
                    accountMap = new Map<Id, Account>([SELECT Id, FamiglieFattCentralizzata__c  FROM Account WHERE Id in:idGGSet]);
                }
                Map<Id,Product2> productMap = new Map<Id, Product2>();
                if(!idProductsSet.isEmpty()) {
                    productMap = new Map<Id, Product2>([SELECT Id, CompatibilitaSquadre__c, Z_Sottogruppo__r.CompatibilitaSquadre__c, Name, ProductCode, Z_Sottogruppo__r.ProductCode, Z_Macrofamiglia__c, Z_Macrofamiglia__r.ProductCode FROM Product2 WHERE Id in:idProductsSet]);
                }
                Map<Id,List<Z_Righe_MDN__c>> trattRigheMap = new Map<Id,List<Z_Righe_MDN__c>>();
                for(Id trattId : trattativaMap.keySet()) {

                    trattRigheMap.put(trattId,new List<Z_Righe_MDN__c>());
                    for (Z_Righe_MDN__c riga : listNew) {
                        if (riga.Trattativa__c == trattId) {
                            List<Z_Righe_MDN__c> rowsListToAdd = trattRigheMap.get(riga.Trattativa__c);
                            rowsListToAdd.add(riga);
                            trattRigheMap.put(trattId,rowsListToAdd);
                        }
                    }
                }

                system.debug('trattRigheMap ' + trattRigheMap);

                Map<String, String> mapCompatibilitaSquadre = new Map<String, String>();
                Schema.DescribeFieldResult fieldResult = Product2.CompatibilitaSquadre__c.getDescribe();
                List<Schema.PicklistEntry> ple2 = fieldResult.getPicklistValues();
                for (Schema.PicklistEntry a : ple2) {
                    mapCompatibilitaSquadre.put(a.getValue(), a.getLabel());
                }

                for(Id trattId : trattRigheMap.keySet()) {

                    String compatSquadraFind = '';
                    Boolean isFattCentrFind = false;
                    Integer countRow = 0;
                    system.debug('Trattativa ' + trattId);
                    Boolean otherRows = false;
                    for(Z_Righe_MDN__c riga :  trattRigheMap.get(trattId)){
                        system.debug(' test riga ' + riga);
                        system.debug(' test riga 2 ' + riga.Z_Prodotto__c);
                        Product2 prod = productMap.get(riga.Z_Prodotto__c);
                        String compatSquadra = prod.Z_Sottogruppo__c!=null? prod.Z_Sottogruppo__r.CompatibilitaSquadre__c : prod.CompatibilitaSquadre__c;

                        if(compatSquadraFind!=compatSquadra && countRow>0 ){ //tra le nuove righe verifico che abbaino la stessa compatibilità
                            riga.addError(' ' + prod.Name + ': ' + Label.ErroreCompatibilita);
                        } else {

                            if(idTrattRow.size()> 0){
                                otherRows = true;
                            }
                            if(otherRows){ //se sono già presenti delle righe verifico la compatibilità presente nelle righe già inserite
                                String compatSquadraPresente = idTrattRow.get(riga.Trattativa__c)!=null && idTrattRow.get(riga.Trattativa__c).Z_Prodotto__r.Z_Sottogruppo__c!=null? idTrattRow.get(riga.Trattativa__c).Z_Prodotto__r.Z_Sottogruppo__r.CompatibilitaSquadre__c : idTrattRow.get(riga.Trattativa__c).Z_Prodotto__r.CompatibilitaSquadre__c;
                                system.debug('compatSquadraPresente ' + compatSquadraPresente);

                                if(compatSquadra!=compatSquadraPresente){
                                    if(String.isNotBlank( mapCompatibilitaSquadre.get(compatSquadraPresente))){
                                        riga.addError(' ' + prod.Name + ': ' + Label.ErroreCompatibilita + ' ' + Label.ErroreCompatibilitaCon +' ' + mapCompatibilitaSquadre.get(compatSquadraPresente));
                                    } else {
                                        riga.addError(' ' + prod.Name + ':' + Label.ErroreCompatibilita + ' ' + Label.ErroreNonCompatibile);
                                    }


                                }
                            }

                            compatSquadraFind = prod.Z_Sottogruppo__c!=null? prod.Z_Sottogruppo__r.CompatibilitaSquadre__c : prod.CompatibilitaSquadre__c;
                        }


                        // accountMap.get(trattativaMap.get(riga.Trattativa__c).GG_Punto_Vendita__c).Z_Fatt_Centr__c

                        if(trattativaMap.get(riga.Trattativa__c)!= null && trattativaMap.get(riga.Trattativa__c).Opportunita__c != null && !trattativaMap.get(riga.Trattativa__c).Opportunita__r.RecordTypeDevName__c.contains('Promo') && !trattativaMap.get(riga.Trattativa__c).Opportunita__r.RecordTypeDevName__c.contains('Vendita_al_banco')){

                           /* system.debug('fc_1 countrow ' + countRow);
                            system.debug('fc_1 centralizzata ' + accountMap.get(trattativaMap.get(riga.Trattativa__c).GG_Punto_Vendita__c).FamiglieFattCentralizzata__c );


                            system.debug('fc_1 famiglie del gg della trattativa ' +  (accountMap.get(trattativaMap.get(riga.Trattativa__c).GG_Punto_Vendita__c).FamiglieFattCentralizzata__c));
                            System.debug('fc_1 product cod del prodotto ' + prod.ProductCode);

                            if(prod.Z_Macrofamiglia__c != null){
                                System.debug('fc_1 product cod della macrofaiglia ' + prod.Z_Macrofamiglia__r.ProductCode);
                            }
*/




                            Boolean isFattCentr = qualifiedFatturCentr(trattativaMap.get(riga.Trattativa__c).Modalita_Recupero__c) && trattativaMap.get(riga.Trattativa__c)!= null &&
                                    trattativaMap.get(riga.Trattativa__c).GG_Punto_Vendita__c != null &&
                                    accountMap.get(trattativaMap.get(riga.Trattativa__c).GG_Punto_Vendita__c) != null &&
                                    accountMap.get(trattativaMap.get(riga.Trattativa__c).GG_Punto_Vendita__c).FamiglieFattCentralizzata__c != null &&
                                    ((accountMap.get(trattativaMap.get(riga.Trattativa__c).GG_Punto_Vendita__c).FamiglieFattCentralizzata__c).contains(prod.ProductCode) ||
                                            (prod.Z_Macrofamiglia__c != null &&  (accountMap.get(trattativaMap.get(riga.Trattativa__c).GG_Punto_Vendita__c).FamiglieFattCentralizzata__c).contains(prod.Z_Macrofamiglia__r.ProductCode)));

                            system.debug('isFattCentrFind ' + isFattCentrFind);
                            system.debug('isFattCentr ' + isFattCentr);

                            if(isFattCentrFind!=isFattCentr && countRow>0 ) { //tra le nuove righe verifico la fatturazione centralizzata
                                riga.addError(' ' + prod.Name + ': ' + Label.ErroreFattCentra + ' ' + Label.ErrFattCentrSelez);
                            } else {
                                if(idTrattRow.size()> 0){
                                    otherRows = true;
                                }

                                if(otherRows){
                                    /*
                                    system.debug('fc_2 countrow ' + countRow);
                                    system.debug('fc_2 centralizzata ' + accountMap.get(trattativaMap.get(riga.Trattativa__c).GG_Punto_Vendita__c).FamiglieFattCentralizzata__c );
                                    system.debug('fc_2 famiglie del gg della trattativa ' +  (idTrattRow.get(riga.Trattativa__c).Trattativa__r.GG_Punto_Vendita__r.FamiglieFattCentralizzata__c));
                                    System.debug('fc_2 product cod del prodotto ' + (idTrattRow.get(riga.Trattativa__c).Z_Prodotto__r.ProductCode));

                                    if(idTrattRow.get(riga.Trattativa__c).Z_Prodotto__r.Z_Macrofamiglia__c!=null){
                                        System.debug('fc_2 product cod del prodotto ' + (idTrattRow.get(riga.Trattativa__c).Z_Prodotto__r.Z_Macrofamiglia__r.ProductCode));
                                    }
                                    */


                                    Boolean fattCentrPresente = qualifiedFatturCentr(trattativaMap.get(riga.Trattativa__c).Modalita_Recupero__c) && idTrattRow.get(riga.Trattativa__c)!=null &&
                                            idTrattRow.get(riga.Trattativa__c).Trattativa__r.GG_Punto_Vendita__c!= null &&
                                            idTrattRow.get(riga.Trattativa__c).Trattativa__r.GG_Punto_Vendita__r.FamiglieFattCentralizzata__c != null &&
                                            ((idTrattRow.get(riga.Trattativa__c).Trattativa__r.GG_Punto_Vendita__r.FamiglieFattCentralizzata__c).contains(idTrattRow.get(riga.Trattativa__c).Z_Prodotto__r.ProductCode) ||
                                                    (idTrattRow.get(riga.Trattativa__c).Z_Prodotto__r.Z_Macrofamiglia__c != null && (idTrattRow.get(riga.Trattativa__c).Trattativa__r.GG_Punto_Vendita__r.FamiglieFattCentralizzata__c).contains(idTrattRow.get(riga.Trattativa__c).Z_Prodotto__r.Z_Macrofamiglia__r.ProductCode)) );

                                    system.debug('fattCentrPresente ' + fattCentrPresente);
                                    if(fattCentrPresente!=isFattCentr){
                                        riga.addError(' ' + prod.Name + ': ' + Label.ErroreFattCentra + ' ' +Label.ErrFattCentrAmm);
                                    }

                                }
                            }


                            isFattCentrFind = qualifiedFatturCentr(trattativaMap.get(riga.Trattativa__c).Modalita_Recupero__c) && trattativaMap.get(riga.Trattativa__c).GG_Punto_Vendita__c != null &&
                                    accountMap.get(trattativaMap.get(riga.Trattativa__c).GG_Punto_Vendita__c) != null &&
                                    accountMap.get(trattativaMap.get(riga.Trattativa__c).GG_Punto_Vendita__c).FamiglieFattCentralizzata__c!= null &&
                                    ((accountMap.get(trattativaMap.get(riga.Trattativa__c).GG_Punto_Vendita__c).FamiglieFattCentralizzata__c).contains(prod.ProductCode) ||
                                            (prod.Z_Macrofamiglia__c != null &&    (accountMap.get(trattativaMap.get(riga.Trattativa__c).GG_Punto_Vendita__c).FamiglieFattCentralizzata__c).contains(prod.Z_Macrofamiglia__r.ProductCode)));

                            system.debug('fc_ isFattCentrFind ' + isFattCentrFind);


                        }
                        countRow ++;
                    }
                }
            }

        }
    }

    //BICSWITCHON POC2-96 aggiunto metodo
    public static Boolean qualifiedFatturCentr(String modRecupero){
        Boolean returnVal = false;
        Utility__c utility = Utility__c.getInstance();
        if(String.isNotBlank(utility.MRFatturazioneCentralizzata__c) && utility.MRFatturazioneCentralizzata__c.contains(modRecupero)){
            returnVal=true;
        }
        return returnVal;
    }

    //BICSWITCHON POC3 segno le righe mdn generate da una oli lavoro con fidelizzazione da oli cliente
    public static void checkRigaFromOliCliente(List<Z_Righe_MDN__c> listNew ) {

       List<Z_Righe_MDN__c> righeList= [SELECT Id, PesoFatturatoTarget__c from Z_Righe_MDN__c WHERE id In :listNew AND Trattativa__r.Tipo_Trattativa__c = '01'];

        if(righeList.size()>0){
            Map<Id,Set<Id>> mdnOliSetMap = new Map<Id,Set<Id>>();
            Set<Id> totalOliIdSet = new Set<Id>();
            for(Z_Righe_MDN__c riga : listNew){
                if(String.isNotBlank(riga.PesoFatturatoTarget__c)){
                    Set<Id> oliIdSet = new Set<Id>();
                    List<String> pesoOliMapList = riga.PesoFatturatoTarget__c.split(';');
                    for(String pesoOliMap : pesoOliMapList) {
                        oliIdSet.add(pesoOliMap.SubStringBefore('|'));
                    }
                    totalOliIdSet.addAll(oliIdSet);
                    mdnOliSetMap.put(riga.Id,oliIdSet);
                }

            }
            if(totalOliIdSet.size()>0){
                List<Z_Righe_MDN__c> righeToUpdate = new List<Z_Righe_MDN__c>();
                List<OpportunityLineItem> oliList = [SELECT Id, OLIcliente__c FROM OpportunityLineItem WHERE Id in :totalOliIdSet];
                for(OpportunityLineItem oli : oliList){
                    for(Z_Righe_MDN__c riga : listNew){
                        Set<Id> oliIdSet = mdnOliSetMap.get(riga.id);
                        system.debug('checkRigaFromOliCliente oliIdSet ' + oliIdSet);
                        system.debug('checkRigaFromOliCliente oli.Id ' + oli.Id);
                        system.debug('checkRigaFromOliCliente oli.OLIcliente__c ' + oli.OLIcliente__c);
                        if(oliIdSet!=null && oliIdSet.contains(oli.Id) && oli.OLIcliente__c!=null){
                            righeToUpdate.add(new Z_Righe_MDN__c(Id = riga.Id,RigaNegoziataDaCliente__c = true));
                        }
                    }
                }

                if(righeToUpdate.size()>0){
                    VariabiliStatiche.runTriggerRigheMDN = false;
                    update righeToUpdate;
                }
            }
        }

    }


    //BICSWITCHON POC4
    public static void setSemaforo(List<Z_Righe_MDN__c> righeList, Map<Id, Z_Righe_MDN__c> mapRigheOld) {
        List<Id> listProductIds = new List<Id>();
        List<Id> listTrattativeIds = new List<Id>();
        List<Id> listIdRigheToUpdate = new List<Id>();
        Map<Id, String> mapRegione = new Map<Id, String>();
        Map<String, String> mapCap = new Map<String, String>();

        List<Id> listMacrofamiglieIds = new List<Id>();
        List<Id> listSquadreIds = new List<Id>();
        Map<String, ConfigurationObject__c> mapProductConfiguration = new Map<String, ConfigurationObject__c>();

        for (Z_Righe_MDN__c riga : righeList) {

            if (mapRigheOld==null || mapRigheOld.get(riga.Id)==null || (riga.Z_Sconto_Extra__c != mapRigheOld.get(riga.Id).Z_Sconto_Extra__c || riga.Recupero_Stimato__c != mapRigheOld.get(riga.Id).Recupero_Stimato__c)) {
                listProductIds.add(riga.Z_Prodotto__c);
                listTrattativeIds.add(riga.Trattativa__c);
                listIdRigheToUpdate.add(riga.Id);
            }
        }

        if(!listTrattativeIds.isEmpty()){//MRicotta Problemi query 06/05/2021
            for (Trattativa__c trat : [SELECT Id, Cliente__c,Cliente__r.BillingState FROM Trattativa__c WHERE Id IN :listTrattativeIds]) {
                mapRegione.put(trat.Id, trat.Cliente__r.BillingState);
            }
        }

        if(!mapRegione.values().isEmpty()) {//MRicotta Problemi query 06/05/2021
            List<Z_CAP__c> listCap = [SELECT id,Z_Provincia__c,RGeo_Soglie__c FROM Z_CAP__c where Z_Provincia__c IN :mapRegione.values()];
            for (Z_CAP__c cap : listCap) {
                mapCap.put(cap.Z_Provincia__c, cap.RGeo_Soglie__c);
            }
        }

        if(!listProductIds.isEmpty()) {//MRicotta Problemi query 06/05/2021
            Map<Id, Product2> mapProduct = new Map<Id, Product2>([SELECT Id, RecordType.Name, Z_Macrofamiglia__c FROM Product2 WHERE Id IN :listProductIds]);
            for (Product2 prod : mapProduct.values()) {
                if (prod.RecordType.Name == 'Macrofamiglia') {
                    listMacrofamiglieIds.add(prod.Id);
                } else {
                    listSquadreIds.add(prod.Id);
                    listMacrofamiglieIds.add(prod.Z_Macrofamiglia__c);
                }
            }

            if(!mapCap.values().isEmpty()){//MRicotta Problemi query 06/05/2021
                List<ConfigurationObject__c> listConfiguration = [SELECT id,SquadraMacrofamiglia__c,Regione__c,Soglia_Recupero__c,Soglia_Extrasconto__c FROM ConfigurationObject__c WHERE Regione__c IN :mapCap.values() AND (SquadraMacrofamiglia__c IN :listMacrofamiglieIds OR SquadraMacrofamiglia__c IN :listSquadreIds )];
                for (ConfigurationObject__c confObj : listConfiguration) {
                    mapProductConfiguration.put(confObj.SquadraMacrofamiglia__c + confObj.Regione__c, confObj);
                }
            }
            for (Z_Righe_MDN__c riga : righeList) {
                if (listIdRigheToUpdate.contains(riga.Id)) {
                    Product2 product = mapProduct.get(riga.Z_Prodotto__c);
                    riga.ValoriSemaforo__c = 'Rosso';

                    if (product != null) {
                        if (product.RecordType.Name == 'Macrofamiglia') {
                            ConfigurationObject__c confObj = mapProductConfiguration.get(product.Id + mapCap.get(mapRegione.get(riga.Trattativa__c)));
                            if (confObj != null) {
                                Decimal sogliaRecupero = confObj.Soglia_Recupero__c;
                                Decimal sogliaScontoExtra = confObj.Soglia_Extrasconto__c;

                                if (riga.Recupero_Stimato__c < sogliaRecupero && riga.Z_Sconto_Extra__c < sogliaScontoExtra) {
                                    riga.ValoriSemaforo__c = 'Verde';
                                }
                            }
                        } else {
                            ConfigurationObject__c confObj = mapProductConfiguration.get(product.Id + mapCap.get(mapRegione.get(riga.Trattativa__c)));
                            if (confObj != null) {
                                Decimal sogliaRecupero = confObj.Soglia_Recupero__c;
                                Decimal sogliaScontoExtra = confObj.Soglia_Extrasconto__c;

                                if (riga.Recupero_Stimato__c < sogliaRecupero && riga.Z_Sconto_Extra__c < sogliaScontoExtra) {
                                    riga.ValoriSemaforo__c = 'Verde';
                                }
                            } else if (product.Z_Macrofamiglia__c != null) {
                                confObj = mapProductConfiguration.get(product.Z_Macrofamiglia__c + mapCap.get(mapRegione.get(riga.Trattativa__c)));
                                if (confObj != null) {
                                    Decimal sogliaRecupero = confObj.Soglia_Recupero__c;
                                    Decimal sogliaScontoExtra = confObj.Soglia_Extrasconto__c;

                                    if (riga.Recupero_Stimato__c < sogliaRecupero && riga.Z_Sconto_Extra__c < sogliaScontoExtra) {
                                        riga.ValoriSemaforo__c = 'Verde';
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }


}