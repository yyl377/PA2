/*
 *  The scanner definition for COOL.
 */

/*
 *  Stuff enclosed in %{ %} in the first section is copied verbatim to the
 *  output, so headers and global definitions are placed here to be visible
 * to the code in the file.  Don't remove anything that was here initially
 */
%option noyywrap
%x COMMENT
%x STRING
%{
#include <cool-parse.h>
#include <stringtab.h>
#include <utilities.h>

/* The compiler assumes these identifiers. */
#define yylval cool_yylval
#define yylex  cool_yylex

/* Max size of string constants */
#define MAX_STR_CONST 1025
#define YY_NO_UNPUT   /* keep g++ happy */

extern FILE *fin; /* we read from this file */

/* define YY_INPUT so we read from the FILE fin:
 * This change makes it possible to use this scanner in
 * the Cool compiler.
 */
#undef YY_INPUT
#define YY_INPUT(buf,result,max_size) \
	if ( (result = fread( (char*)buf, sizeof(char), max_size, fin)) < 0) \
		YY_FATAL_ERROR( "read() in flex scanner failed");

char string_buf[MAX_STR_CONST]; /* to assemble string constants */
char *string_buf_ptr;

extern int curr_lineno;
extern int verbose_flag;

extern YYSTYPE cool_yylval;

/*
 *  Add Your own definitions here
 */
static int comment_level;

%}


/*
 * Define names for regular expressions here.
 * 将重复使用的正则表达式定义为宏, 提升代码可读性.
 */

DARROW          	=>
ASSIGN          	<-
LE			<=
CLASS			[cc][lL][aA][sS][sS]
ELSE			[eE][lL][sS][eE]
FI			[fF][iI]
IF			[iI][fF]
IN			[iI][nN]
INHERITS		[iI][nN][hH][eE][rR][iI][tT][sS]
LET			[lL][eE][tT]
LOOP			[lL][oO][oO][pP]
POOL			[pP][oO][oO][lL]
THEN			[tT][hH][eE][nN]
WHILE			[wW][hH][iI][lL][eE]
CASE			[cC][aA][sS][eE]
ESAC			[eE][sS][aA][cC]
OF			[oO][fF]
NEW			[nN][eE][wW]
ISVOID			[iI][sS][vV][oO][iI][dD]
NOT			[nN][oO][tT]
DIGIT			[0-9]
BOOL_CONST		(t[rR][uU][eE])|(f[aA][lL][sS][eE])
TYPEID			[A-Z][a-zA-Z0-9_]*
OBJECTID		[a-z][a-zA-Z0-9_]*
WHITE_SPACE		[ \t\f\r\v]+ 

%%

 /*
  *  Nested comments
  */
"--".*			{	 /* 单行注释 */ 	}
"(*"			{
				BEGIN(COMMENT); /* 切换至COMMENT状态 */
				comment_level = 1; /* 嵌套层数设为1 */
			}
<COMMENT>"(*"		{ 	comment_level++; 	} /* 嵌套层数加1 */
<COMMENT>"*)"		{
				comment_level--;  /* 嵌套层数减1 */
				if(comment_level == 0) {   /* 若层数为0, 切换回初始状态 */
					BEGIN(INITIAL);
				}
			}
<COMMENT><<EOF>>	{
				cool_yylval.error_msg = "EOF in comment";
				BEGIN(INITIAL);  /* 强制退出COMMENT状态, 避免后续解析异常 */
				return ERROR;
			}
<COMMENT>\n		{	curr_lineno++;		}
<COMMENT>.		{	/* 忽略注释内容 */	}  /* 注释内普通字符, 直接忽略 */
"*)"			{
				cool_yylval.error_msg = "Unmatched *)";
				return ERROR;
			}


 /*
  *  The multiple-character operators.
  */
{DARROW}		{ 	return (DARROW);	}
{LE}			{ 	return (LE);		}
{ASSIGN}		{ 	return (ASSIGN);	}


 /*
  *  Single-character operators
  */
"+"			{ 	return '+';		}
"-"			{ 	return '-';		}
"*"			{ 	return '*';		}
"/"			{	return '/'; 		}
"~"			{ 	return '~'; 		}
"<"			{ 	return '<'; 		}
"="			{ 	return '='; 		}
"."			{ 	return '.'; 		}
"@"			{ 	return '@'; 		}
","			{ 	return ','; 		}
":"			{ 	return ':'; 		}
";"			{ 	return ';'; 		}
"("			{ 	return '('; 		}
")"			{ 	return ')'; 		}
"{"			{ 	return '{'; 		}
"}"			{ 	return '}'; 		}




 /*
  * Keywords are case-insensitive except for the values true and false,
  * which must begin with a lower-case letter.
  */
{CLASS}			{ 	return (CLASS); 	}
{ELSE}			{ 	return (ELSE); 		}
{FI}			{ 	return (FI);		}
{IF}			{ 	return (IF); 		}
{IN}			{ 	return (IN); 		}
{INHERITS}		{ 	return (INHERITS); 	}
{LET}			{ 	return (LET); 		}
{LOOP}			{ 	return (LOOP); 		}
{POOL}			{ 	return (POOL); 		}
{THEN}			{ 	return (THEN); 		}
{WHILE}			{ 	return (WHILE); 	}
{CASE}			{ 	return (CASE); 		}
{ESAC}			{ 	return (ESAC); 		}
{OF}			{ 	return (OF); 		}
{NEW}			{ 	return (NEW); 		}
{ISVOID}		{ 	return (ISVOID); 	}
{NOT}			{ 	return (NOT); 		}
t[rR][uU][eE]		{
				cool_yylval.boolean = 1;
				return BOOL_CONST;
			}
f[aA][lL][sS][eE]	{
				cool_yylval.boolean = 0;
				return BOOL_CONST;
			}
{TYPEID}		{
				cool_yylval.symbol = stringtable.add_string(yytext);
				return (TYPEID);
			}
{OBJECTID}		{
				cool_yylval.symbol = stringtable.add_string(yytext);
				return (OBJECTID);
			}
{DIGIT}+		{
				cool_yylval.symbol = stringtable.add_string(yytext);
				return INT_CONST;
			}


 /*
  *  String constants (C syntax)
  *  Escape sequence \c is accepted for all characters c. Except for 
  *  \n \t \b \f, the result is c.
  *
  */
\"			{
				BEGIN(STRING);   /* 切换至STRING状态 */
				string_buf_ptr = string_buf;  /* 重置缓冲区指针至起始位置 */
			}
<STRING>\"		{
				BEGIN(INITIAL);  /* 切换至初始状态 */
				*string_buf_ptr = '\0';  /* 在缓冲区末尾添加字符串终止符 */
				if(string_buf_ptr - string_buf >= MAX_STR_CONST - 1) {
					cool_yylval.error_msg = "String constant too long";
					return ERROR;
				}
				cool_yylval.symbol = stringtable.add_string(string_buf);
				return STR_CONST;
			}
<STRING>\n		{
				curr_lineno++;
				BEGIN(INITIAL);  /* 强制退出STRING状态, 字符串不允许换行 */
				cool_yylval.error_msg = "Unterminated string constant";
				return ERROR;
			}
<STRING><<EOF>>		{
				BEGIN(INITIAL);  /* 强制退出STRING状态 */
				cool_yylval.error_msg = "EOF in string constant";
				return ERROR;
			}
<STRING>\\n		{	*string_buf_ptr++ = '\n';	}
<STRING>\\t		{	*string_buf_ptr++ = '\t';	}
<STRING>\\b		{	*string_buf_ptr++ = '\b';	}
<STRING>\\f		{	*string_buf_ptr++ = '\f';	}
<STRING>\\.		{	*string_buf_ptr++ = yytext[1];	}
<STRING>.		{
				if(yytext[0] == '\0'){
					cool_yylval.error_msg = "String contains null character.";
					BEGIN(INITIAL);
					return ERROR;
				}
				/* 检查字符串长度是否超长 */
				if(string_buf_ptr - string_buf >= MAX_STR_CONST - 1){
					cool_yylval.error_msg = "String constant too long";
					BEGIN(INITIAL);
					return ERROR;
				}
				*string_buf_ptr++ = yytext[0];
			}


{WHITE_SPACE}		{	/* 忽略空白字符 */	}
\n			{	curr_lineno++;		}


.			{
				cool_yylval.error_msg = yytext;
				return ERROR;
			}

%%
