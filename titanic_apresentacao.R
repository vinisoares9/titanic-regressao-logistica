# Quem sobreviveu ao Titanic? - Regressao logistica com dados do Kaggle
# Dados: https://www.kaggle.com/competitions/titanic/data (arquivo train.csv)
# Rode um bloco por vez: selecione as linhas e aperte Ctrl+Enter.
# Pacote necessario (instalar uma vez no Console): install.packages("MASS")

# ---- Bloco 1: ler os dados ----
# Salve o train.csv na mesma pasta deste script e use
# Session > Set Working Directory > To Source File Location
library(MASS)   # contem a funcao stepAIC()
titanic <- read.csv("train.csv", na.strings = c("", "NA"))
str(titanic)
table(titanic$Survived)               # 0 = morreu, 1 = sobreviveu
prop.table(table(titanic$Survived))
colSums(is.na(titanic))               # quantos valores faltam em cada coluna

# ---- Bloco 2: preparar os dados ----
# Resposta como fator com nomes claros ("nao" e o 1o nivel, "sim" o 2o)
titanic$Survived <- factor(titanic$Survived, levels = c(0, 1),
                           labels = c("nao", "sim"))
titanic$Pclass   <- factor(titanic$Pclass)        # classe: 1, 2 ou 3
titanic$Sex      <- factor(titanic$Sex)           # female / male
# Embarked: 2 passageiros sem porto -> usa o mais comum ("S" = Southampton)
titanic$Embarked[is.na(titanic$Embarked)] <- "S"
titanic$Embarked <- factor(titanic$Embarked)
# Age: 177 passageiros sem idade -> usa a mediana do seu sexo e classe
titanic$Age <- ave(titanic$Age, titanic$Sex, titanic$Pclass,
                   FUN = function(x) ifelse(is.na(x), median(x, na.rm = TRUE), x))
# Fica so com as colunas que fazem sentido como preditoras
# (Name, Ticket e PassengerId sao identificadores; Cabin falta em 77% dos casos)
dados <- titanic[, c("Survived", "Pclass", "Sex", "Age", "SibSp",
                     "Parch", "Fare", "Embarked")]
str(dados)
colSums(is.na(dados))                 # agora nao falta nada

# ---- Bloco 3: um primeiro olhar ----
table(Sexo = dados$Sex, Sobreviveu = dados$Survived)
round(prop.table(table(dados$Sex, dados$Survived), 1), 2)     # por linha
round(prop.table(table(dados$Pclass, dados$Survived), 1), 2)

# ---- Bloco 4: modelo com todas as variaveis ----
fit1 <- glm(Survived ~ ., family = "binomial", data = dados)
summary(fit1)

# ---- Bloco 5: selecao automatica de variaveis ----
fit2 <- stepAIC(fit1)
summary(fit2)
AIC(fit1)
AIC(fit2)

# ---- Bloco 6: interpretando os efeitos (razoes de chances) ----
round(exp(coef(fit2)), 3)
exp(10 * coef(fit2)["Age"])           # efeito de 10 anos a mais de idade

# ---- Bloco 7: alguma variavel poderia sair? ----
drop1(fit2, test = "Chisq")

# ---- Bloco 8: Jack e Rose ----
# Jack: homem, 20 anos, 3a classe, viajando sozinho
# Rose: mulher, 17 anos, 1a classe, com a mae (Parch = 1) e o noivo (SibSp = 0)
personagens <- data.frame(
  Pclass = factor(c(3, 1), levels = c(1, 2, 3)),
  Sex = factor(c("male", "female"), levels = c("female", "male")),
  Age = c(20, 17), SibSp = c(0, 0), Parch = c(0, 1),
  Fare = c(8, 100), Embarked = factor(c("S", "S"), levels = c("C", "Q", "S")),
  row.names = c("Jack", "Rose"))
eta <- predict(fit2, newdata = personagens)   # escala logit
eta
round(plogis(eta), 3)                         # probabilidade de sobreviver

# ---- Bloco 9: o modelo acerta? ----
prob <- predict(fit2, type = "response")
prev <- ifelse(prob > 0.5, "sim", "nao")
table(Previsto = prev, Real = dados$Survived)
mean(prev == dados$Survived)           # taxa de acerto do modelo
mean(dados$Survived == "nao")          # acerto chutando sempre "morreu"
boxplot(prob ~ dados$Survived, col = c("#fdae61", "#abd9e9"),
        names = c("Morreu", "Sobreviveu"), xlab = "",
        ylab = "Probabilidade prevista de sobreviver",
        main = "O modelo separa os dois grupos?")
abline(h = 0.5, lty = 2)

# ---- Bloco 10: grafico das curvas por sexo e classe ----
idades <- 0:80
cores  <- c("#1b9e77", "#7570b3", "#d95f02")
plot(NA, xlim = c(0, 80), ylim = c(0, 1),
     xlab = "Idade (anos)", ylab = "P(sobreviver)",
     main = "Probabilidade de sobreviver por idade, sexo e classe")
for (cl in 1:3) {
  for (sx in c("female", "male")) {
    grade <- data.frame(Pclass = factor(cl, levels = 1:3),
                        Sex = factor(sx, levels = c("female", "male")),
                        Age = idades, SibSp = 0, Parch = 0, Fare = 15,
                        Embarked = factor("S", levels = c("C", "Q", "S")))
    lines(idades, predict(fit2, grade, type = "response"), lwd = 3,
          col = cores[cl], lty = ifelse(sx == "female", 1, 2))
  }
}
points(personagens$Age, plogis(eta), pch = 18, cex = 2.5, col = "red")
text(personagens$Age, plogis(eta), rownames(personagens), pos = 4, font = 2)
legend("topright", bty = "n", cex = 0.75,
       legend = c("1a classe", "2a classe", "3a classe", "mulheres", "homens"),
       col = c(cores, "black", "black"), lwd = 3, lty = c(1, 1, 1, 1, 2))

# ---- Bloco 11: Parte B - estatisticas descritivas e testes de hipotese ----
# Idade original (antes do preenchimento das idades faltantes no Bloco 2)
idade <- read.csv("train.csv")$Age

# Estatisticas descritivas da idade e da tarifa
mean(idade, na.rm = TRUE)                  # media
median(idade, na.rm = TRUE)                # mediana
sd(idade, na.rm = TRUE)                    # desvio-padrao
summary(idade)                             # minimo, quartis, maximo e NAs
mean(dados$Fare); median(dados$Fare); sd(dados$Fare)

# Media da idade e da tarifa por grupo (morreu x sobreviveu)
tapply(idade, dados$Survived, mean, na.rm = TRUE)
tapply(dados$Fare, dados$Survived, median)

# Graficos
hist(idade, breaks = 20, col = "#abd9e9", border = "white",
     main = "Distribuicao da idade dos passageiros",
     xlab = "Idade (anos)", ylab = "Frequencia")
abline(v = mean(idade, na.rm = TRUE), col = "red", lwd = 2)
abline(v = median(idade, na.rm = TRUE), col = "blue", lwd = 2, lty = 2)
legend("topright", bty = "n", lwd = 2, lty = c(1, 2), col = c("red", "blue"),
       legend = c("media", "mediana"))

barplot(prop.table(table(dados$Survived, dados$Sex), 2),
        col = c("#fdae61", "#abd9e9"), names.arg = c("Mulheres", "Homens"),
        ylab = "Proporcao", main = "Sobrevivencia por sexo", ylim = c(0, 1.2),
        legend.text = c("Morreu", "Sobreviveu"),
        args.legend = list(x = "top", horiz = TRUE, bty = "n"))

# Testes de hipotese (nivel de significancia de 5%)
# Teste qui-quadrado: H0 = sobrevivencia independe do sexo
chisq.test(table(dados$Sex, dados$Survived))
# Teste qui-quadrado: H0 = sobrevivencia independe da classe
chisq.test(table(dados$Pclass, dados$Survived))
# Teste t: H0 = idade media igual entre quem morreu e quem sobreviveu
t.test(idade ~ dados$Survived)
