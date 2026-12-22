function s=v6_mcnemar(a,b)
assert(isequal(a.Actual,b.Actual)&&isequal(a.ProcessedPath,b.ProcessedPath));
x=a.Predicted==a.Actual;y=b.Predicted==b.Actual;
n01=sum(~x&y);n10=sum(x&~y);n=n01+n10;
if n==0,p=1;else,p=min(1,2*binocdf(min(n01,n10),n,.5));end
s=struct('FirstWrongSecondCorrect',n01,'FirstCorrectSecondWrong',n10,'ExactTwoSidedP',p,'BonferroniP',min(1,3*p),'FamilySize',3);
end
