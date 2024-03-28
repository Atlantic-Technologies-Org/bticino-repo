/**
 * Created by mmarinelli on 21/09/2020.
 */

global class Batch_ChangeEmailTemplateDeveloperName implements Database.Batchable<SObject>, Database.Stateful {
    //global Datetime dStart{get;set;}

    global Database.Querylocator start(Database.BatchableContext bc) {
        Datetime dEnd = Datetime.now();
        System.debug('###MIRKO::dEnd1::'+dEnd);
        Integer mill = dEnd.millisecond();
        Integer year = dEnd.year();
        Integer month = dEnd.month();
        Integer day = dEnd.day();
        Integer hour = dEnd.hour();
        Integer minutes = dEnd.minute();
        Integer seconds = dEnd.second();

        dEnd = Datetime.newInstance(year, month, day, 0, 0, 0);
        dEnd = dEnd.addDays(-1);
        System.debug('###MIRKO::dEnd2::'+dEnd);

        //dStart = dEnd.addMinutes(-6);
        //System.debug('###MIRKO::dStart::'+dStart);

        //String query = 'SELECT Id,Name,DeveloperName,CreatedDate FROM EmailTemplate WHERE CreatedDate >=: dStart AND CreatedDate <=: dEnd';
        String query = 'SELECT Id,Name,DeveloperName,CreatedDate FROM EmailTemplate WHERE CreatedDate >=: dEnd';
        if(Test.isRunningTest()){query = 'SELECT Id,Name,DeveloperName,CreatedDate FROM EmailTemplate WHERE CreatedDate >=: dEnd LIMIT 1';}

        return Database.getQueryLocator(query);
    }

    global void execute(Database.BatchableContext bc, List<EmailTemplate> listEmailTemplate){
        /*
        Datetime dStart = Datetime.now();
        System.debug('###MIRKO::dStart::'+dStart);
        //Integer mill = dStart.millisecond();
        Integer year = dStart.year();
        Integer month = dStart.month();
        Integer day = dStart.day();
        Integer hour = dStart.hour();
        Integer minutes = dStart.minute();
        Integer seconds = dStart.second();


        dStart = Datetime.newInstance(year, month, day, hour, minutes, seconds);
        dStart = dStart.addMinutes(-6);
        */

        List<EmailTemplate> listET2Upd = new List<EmailTemplate>();
        for(EmailTemplate myET: listEmailTemplate){
            String myNameReplace = '';
            myNameReplace = myET.Name.replaceAll('ò','');
            myNameReplace = myNameReplace.replaceAll('à','');
            myNameReplace = myNameReplace.replaceAll('ù','');
            myNameReplace = myNameReplace.replaceAll('é','');
            myNameReplace = myNameReplace.replaceAll('è','');
            myNameReplace = myNameReplace.replaceAll('\'','_');
            myNameReplace = myNameReplace.replaceAll('\\?','');
            myNameReplace = myNameReplace.replaceAll('!','');

            List<String> myListName = myNameReplace.split(' ');
            for(Integer i=0;i<myListName.size();i++){
                if(i==0){
                    myNameReplace=myListName[0];
                }
                else{
                    myNameReplace=myNameReplace+'_'+myListName[i];
                }
            }
            myNameReplace = myNameReplace.replaceAll('__','_');

            if(myNameReplace==myET.DeveloperName){
                continue;
            }
            else{
                myET.DeveloperName = myNameReplace;
                listET2Upd.add(myET);
            }

        }
        if(!listET2Upd.isEmpty()){update listET2Upd;}
    }
    global void finish(Database.BatchableContext bc){}


}