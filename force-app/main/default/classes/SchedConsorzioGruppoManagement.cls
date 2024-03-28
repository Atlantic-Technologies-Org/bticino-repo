/**
 * Created by mmarinelli on 25/05/2022.
 * TestClass: SchedConsorzioGruppoManagementTest
 */

public with sharing class SchedConsorzioGruppoManagement implements Schedulable{
    public void execute(SchedulableContext sc) {
        Database.executeBatch(new BatchConsorzioGruppoManagement(),200);
    }
}